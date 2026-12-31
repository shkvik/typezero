#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t length, letters;
    cin >> length >> letters;
    vector<int64_t> signs(2 * length + 1);
    vector<vector<int64_t>> divisors(2 * length + 1);
    signs[1] = 1;

    for (int64_t divisor = 1; divisor <= 2 * length; divisor++) {
        int64_t sign = signs[divisor];

        if (sign == 0) {
            continue;
        }

        for (int64_t number = divisor; number <= 2 * length; number += divisor) {
            divisors[number].push_back(divisor);

            if (number > divisor) {
                signs[number] -= sign;
            }
        }
    }

    vector<int64_t> powers = {1};

    for (int64_t index = 0; index < length; index++) {
        powers.push_back(powers.back() * letters % modulo);
    }

    int64_t total = 0;

    for (int64_t common = 1; common < length; common++) {
        int64_t most = (length - 1) / common;

        for (int64_t sum = 2; sum <= 2 * most; sum++) {
            int64_t from = max<int64_t>(1, sum - most);
            int64_t to = min(most, sum - 1);
            int64_t pairs = 0;

            for (int64_t divisor : divisors[sum]) {
                pairs += signs[divisor] * (to / divisor - (from - 1) / divisor);
            }

            total = (total + pairs * powers[max(common, sum * common - length)]) % modulo;
        }
    }

    cout << total * power(powers[length], modulo - 2, modulo) % modulo << '\n';
}
