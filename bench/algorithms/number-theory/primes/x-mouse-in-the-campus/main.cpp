#include "../../../shared/shared.hpp"

using namespace std;

// The product of numbers up to 2^47, where int64_t is not enough: the second factor goes in parts of 15 bits.
int64_t product(int64_t a, int64_t b, int64_t modulo) {
    int64_t result = 0;

    for (int shift = 45; shift >= 0; shift -= 15) {
        result = (result * 32768 + a * (b >> shift & 32767)) % modulo;
    }

    return result;
}

int64_t raised(int64_t base, int64_t exponent, int64_t modulo) {
    int64_t result = 1 % modulo;
    int64_t square = base % modulo;

    for (int64_t left = exponent; left > 0; left /= 2) {
        if (left % 2 == 1) {
            result = product(result, square, modulo);
        }

        square = product(square, square, modulo);
    }

    return result;
}

struct Prime {
    int64_t value;
    int64_t count;
    // The orders of the factor modulo each power of the prime.
    vector<int64_t> orders = {};
};

vector<Prime> primesOf(int64_t rest) {
    vector<Prime> primes;

    for (int64_t divisor = 2; divisor * divisor <= rest; divisor++) {
        int64_t count = 0;

        while (rest % divisor == 0) {
            rest /= divisor;
            count++;
        }
        if (count > 0) {
            primes.push_back({divisor, count});
        }
    }
    if (rest > 1) {
        primes.push_back({rest, 1});
    }

    return primes;
}

int64_t orderOf(int64_t factor, const Prime& prime, int64_t count) {
    int64_t modulo = 1;

    for (int64_t index = 0; index < count; index++) {
        modulo *= prime.value;
    }

    int64_t order = modulo / prime.value * (prime.value - 1);
    vector<Prime> candidates = primesOf(prime.value - 1);

    if (count > 1) {
        candidates.push_back(prime);
    }

    for (const Prime& own : candidates) {
        while (order % own.value == 0 && raised(factor, order / own.value, modulo) == 1 % modulo) {
            order /= own.value;
        }
    }

    return order;
}

int64_t traps(const vector<Prime>& primes, size_t place, int64_t size, int64_t order) {
    if (place == primes.size()) {
        return size / order;
    }

    int64_t total = traps(primes, place + 1, size, order);
    int64_t scale = 1;

    for (int64_t step : primes[place].orders) {
        total += traps(primes, place + 1, size * scale * (primes[place].value - 1), lcm(order, step));
        scale *= primes[place].value;
    }

    return total;
}

int main() {
    int64_t rooms, factor;
    cin >> rooms >> factor;
    vector<Prime> primes = primesOf(rooms);

    for (Prime& prime : primes) {
        for (int64_t count = 1; count <= prime.count; count++) {
            prime.orders.push_back(orderOf(factor, prime, count));
        }
    }

    cout << traps(primes, 0, 1, 1) << '\n';
}
