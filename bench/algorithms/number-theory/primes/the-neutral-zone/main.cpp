#include "../../../shared/shared.hpp"

using namespace std;

// All the sums are taken modulo 2^32, so they are kept in uint32_t.
uint32_t sumOfPowers(uint64_t count, int degree) {
    uint64_t line = count * (count + 1) / 2;

    if (degree == 0) {
        return count;
    }
    if (degree == 1) {
        return line;
    }
    if (degree == 3) {
        return uint32_t(line) * uint32_t(line);
    }

    return line % 3 == 0 ? uint32_t(line / 3) * uint32_t(2 * count + 1)
                         : uint32_t(line) * uint32_t((2 * count + 1) / 3);
}

uint32_t powerOf(uint32_t base, int degree) {
    uint32_t result = 1;

    for (int step = 0; step < degree; step++) {
        result *= base;
    }

    return result;
}

struct Sieve {
    int64_t size;
    int64_t middle = 0;
    vector<int64_t> primes;
    // The different values of size / k, the largest one first.
    vector<int64_t> points;

    explicit Sieve(int64_t size) : size(size) {
        while ((middle + 1) * (middle + 1) <= size) {
            middle++;
        }

        vector<bool> isComposite(middle + 1);

        for (int64_t number = 2; number <= middle; number++) {
            if (isComposite[number]) {
                continue;
            }

            primes.push_back(number);

            for (int64_t other = number * number; other <= middle; other += number) {
                isComposite[other] = true;
            }
        }

        for (int64_t value = size; value > 0; value = size / (size / value + 1)) {
            points.push_back(value);
        }
    }

    size_t place(int64_t value) const {
        return value <= middle ? points.size() - value : size / value - 1;
    }

    // The sums of the powers of the primes up to each point.
    vector<uint32_t> primeSums(int degree) const {
        vector<uint32_t> sums;

        for (int64_t point : points) {
            sums.push_back(sumOfPowers(point, degree) - 1);
        }

        for (int64_t prime : primes) {
            uint32_t weight = powerOf(prime, degree);
            uint32_t before = sums[place(prime - 1)];

            for (size_t index = 0; index < points.size() && points[index] >= prime * prime; index++) {
                sums[index] -= weight * (sums[place(points[index] / prime)] - before);
            }
        }

        return sums;
    }

    uint32_t part(int degree) const {
        vector<uint32_t> sums = primeSums(degree);
        uint32_t result = 0;

        for (int64_t prime : primes) {
            int64_t count = 0;

            for (int64_t left = size / prime; left > 0; left /= prime) {
                count += left;
            }

            result += powerOf(prime, degree) * uint32_t(count);
        }

        for (size_t index = 0; index < points.size() && points[index] > middle; index++) {
            int64_t lower = max(middle, at(points, index + 1));
            result += (sums[index] - sums[place(lower)]) * uint32_t(size / points[index]);
        }

        return result;
    }
};

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> factors = readInts(4);
    Sieve sieve(size);
    uint32_t total = 0;

    for (int degree = 0; degree < 4; degree++) {
        total += sieve.part(degree) * uint32_t(factors[3 - degree]);
    }

    cout << total << '\n';
}
