#include "../../../shared/shared.hpp"

using namespace std;

int64_t inverseOf(int64_t value, int64_t modulo) {
    int64_t a = value;
    int64_t b = modulo;
    int64_t x = 1;
    int64_t y = 0;

    while (b != 0) {
        int64_t share = a / b;
        a = exchange(b, a - share * b);
        x = exchange(y, x - share * y);
    }

    return (x % modulo + modulo) % modulo;
}

// A prime factor of the modulo with its powers and its exponents in the factorials.
struct Prime {
    int64_t value;
    vector<int64_t> powers;
    vector<int64_t> exponents = {0};
};

// Binomials modulo any number: the primes of the modulo are kept apart from the factorials.
class Binomials {
    int64_t modulo;
    vector<Prime> primes;
    vector<int64_t> direct;
    vector<int64_t> turned;

    void include(int64_t value, int64_t size) {
        Prime prime = {value, {1 % modulo}};

        for (int64_t index = 0; index < size; index++) {
            prime.powers.push_back(prime.powers.back() * value % modulo);
        }

        primes.push_back(prime);
    }

public:
    Binomials(int64_t modulo, int64_t size) : modulo(modulo), direct(size + 1, 1 % modulo), turned(size + 1) {
        int64_t left = modulo;

        for (int64_t factor = 2; factor * factor <= left; factor++) {
            if (left % factor == 0) {
                include(factor, size);
            }

            while (left % factor == 0) {
                left /= factor;
            }
        }
        if (left > 1) {
            include(left, size);
        }

        vector<int64_t> rests(size + 1, 1);

        for (int64_t number = 1; number <= size; number++) {
            int64_t rest = number;

            for (Prime& prime : primes) {
                int64_t times = prime.exponents.back();

                for (; rest % prime.value == 0; rest /= prime.value) {
                    times++;
                }

                prime.exponents.push_back(times);
            }

            rests[number] = rest % modulo;
            direct[number] = direct[number - 1] * rests[number] % modulo;
        }

        turned[size] = inverseOf(direct[size], modulo);

        for (int64_t number = size; number > 0; number--) {
            turned[number - 1] = turned[number] * rests[number] % modulo;
        }
    }

    int64_t choose(int64_t all, int64_t taken) const {
        if (taken < 0 || taken > all) {
            return 0;
        }

        int64_t rest = all - taken;
        int64_t result = direct[all] * turned[taken] % modulo * turned[rest] % modulo;

        for (const Prime& prime : primes) {
            int64_t own = prime.exponents[all] - prime.exponents[taken] - prime.exponents[rest];
            result = result * prime.powers[own] % modulo;
        }

        return result;
    }
};

int main() {
    int64_t people, modulo, low, high;
    cin >> people >> modulo >> low >> high;
    Binomials binomials(modulo, people);
    int64_t answer = 0;

    for (int64_t paying = 0; paying <= people; paying++) {
        int64_t top = min(high, paying);
        int64_t from = low + ((paying - low) & 1);
        int64_t to = top - ((top - paying) & 1);

        if (from <= to) {
            int64_t first = binomials.choose(paying, (paying - from) / 2);
            int64_t second = binomials.choose(paying, (paying - to) / 2 - 1);
            answer =
                (answer + binomials.choose(people, paying) * ((first - second + modulo) % modulo)) % modulo;
        }
    }

    cout << answer % modulo << '\n';
}
