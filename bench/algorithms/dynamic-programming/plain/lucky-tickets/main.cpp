#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size, kinds;
    cin >> size >> kinds;
    vector<int64_t> digits = readInts(kinds);
    ranges::sort(digits);
    int64_t half = size / 2;
    int64_t most = half * (digits.back() - digits[0]);
    // The coefficients of a power of a polynomial, each one from the ones before it.
    vector<int64_t> inverses = {0, 1};
    vector<int64_t> coefficients = {1};
    int64_t total = 1;

    for (int64_t sum = 1; sum <= most; sum++) {
        if (sum > 1) {
            inverses.push_back((modulo - modulo / sum) * inverses[modulo % sum] % modulo);
        }

        int64_t value = 0;

        for (size_t index = 1; index < digits.size(); index++) {
            int64_t step = digits[index] - digits[0];

            if (step <= sum) {
                value = (value + (half * step - (sum - step)) * coefficients[sum - step]) % modulo;
            }
        }

        value = (value + modulo) % modulo * inverses[sum] % modulo;
        coefficients.push_back(value);
        total = (total + value * value) % modulo;
    }

    cout << total << '\n';
}
