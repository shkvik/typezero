#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t length, most;
    cin >> length >> most;
    vector<int64_t> powers(most + 1);
    vector<int64_t> mobius(most + 1);
    vector<bool> isComposite(most + 1);
    vector<int64_t> primes;
    powers[1] = 1;
    mobius[1] = 1;

    for (int64_t value = 2; value <= most; value++) {
        if (!isComposite[value]) {
            primes.push_back(value);
            mobius[value] = -1;
            powers[value] = power(value, length, modulo);
        }

        for (int64_t prime : primes) {
            int64_t product = value * prime;

            if (product > most) {
                break;
            }

            isComposite[product] = true;
            powers[product] = powers[value] * powers[prime] % modulo;

            if (value % prime == 0) {
                break;
            }

            mobius[product] = -mobius[value];
        }
    }

    vector<int64_t> changes(most + 1);

    for (int64_t divisor = 1; divisor <= most; divisor++) {
        int64_t sign = mobius[divisor];

        if (sign == 0) {
            continue;
        }

        for (int64_t times = 1; times * divisor <= most; times++) {
            changes[times * divisor] += sign * (powers[times] - powers[times - 1]);
        }
    }

    int64_t count = 0;
    int64_t total = 0;

    for (int64_t bound = 1; bound <= most; bound++) {
        count = ((count + changes[bound]) % modulo + modulo) % modulo;
        total = (total + (count ^ bound)) % modulo;
    }

    cout << total << '\n';
}
