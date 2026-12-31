#include "../../../shared/shared.hpp"

using namespace std;

map<int64_t, int64_t> factorsOf(int64_t first, int64_t second) {
    map<int64_t, int64_t> factors;

    for (int64_t rest : {first, second}) {
        for (int64_t prime = 2; prime * prime <= rest; prime++) {
            while (rest % prime == 0) {
                factors[prime]++;
                rest /= prime;
            }
        }
        if (rest > 1) {
            factors[rest]++;
        }
    }

    return factors;
}

pair<int64_t, int64_t> solve(int64_t limit, int64_t first, int64_t second) {
    vector<int64_t> divisors = {1};
    vector<int64_t> strides;

    for (auto [prime, power] : factorsOf(first, second)) {
        int64_t stride = ssize(divisors);
        strides.push_back(stride);

        for (int64_t index = 0; index < stride * power; index++) {
            divisors.push_back(divisors[index] * prime);
        }
    }

    // The largest divisor of each divisor that is not above the limit.
    vector<int64_t> best;
    int64_t rows = 0;
    int64_t mixed = 0;

    for (int64_t index = 0; index < ssize(divisors); index++) {
        int64_t divisor = divisors[index];
        int64_t largest = divisor <= limit ? divisor : 1;

        if (divisor > limit) {
            for (int64_t stride : strides) {
                if (stride <= index && divisor % divisors[index - stride] == 0) {
                    largest = max(largest, best[index - stride]);
                }
            }
        }

        best.push_back(largest);
        int64_t row = divisor / largest;

        if (row <= limit) {
            rows++;
            mixed ^= row;
        }
    }

    return {rows, mixed};
}

int main() {
    int tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t limit, first, second;
        cin >> limit >> first >> second;
        auto [rows, mixed] = solve(limit, first, second);
        cout << rows << ' ' << mixed << '\n';
    }
}
