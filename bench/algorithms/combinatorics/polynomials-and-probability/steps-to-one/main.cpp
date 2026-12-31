#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t most;
    cin >> most;
    vector<int64_t> mobius(most + 1);
    mobius[1] = 1;
    int64_t result = 1;

    for (int64_t divisor = 1; divisor <= most; divisor++) {
        int64_t sign = mobius[divisor];

        if (sign == 0) {
            continue;
        }

        for (int64_t place = 2 * divisor; place <= most; place += divisor) {
            mobius[place] -= sign;
        }
        if (divisor > 1) {
            int64_t own = most / divisor;
            result += modulo - sign * (own * power(most - own, modulo - 2, modulo) % modulo);
        }
    }

    cout << result % modulo << '\n';
}
