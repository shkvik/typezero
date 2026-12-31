#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

vector<int64_t> primesOf(int64_t rest) {
    vector<int64_t> primes;

    for (int64_t factor = 2; factor * factor <= rest; factor++) {
        if (rest % factor == 0) {
            primes.push_back(factor);
        }

        while (rest % factor == 0) {
            rest /= factor;
        }
    }
    if (rest > 1) {
        primes.push_back(rest);
    }

    return primes;
}

int main() {
    int64_t divisor, sum;
    cin >> divisor >> sum;

    if (sum % divisor != 0) {
        cout << "0\n";

        return 0;
    }

    int64_t whole = sum / divisor;
    vector<int64_t> primes = primesOf(whole);
    int64_t total = 0;

    for (int64_t mask = 0; mask < 1 << primes.size(); mask++) {
        int64_t part = 1;
        int64_t sign = 1;

        for (size_t index = 0; index < primes.size(); index++) {
            if ((mask >> index & 1) == 1) {
                part *= primes[index];
                sign = -sign;
            }
        }

        total += sign * power(2, whole / part - 1, modulo);
    }

    cout << (total % modulo + modulo) % modulo << '\n';
}
