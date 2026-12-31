#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size, value, x, y, m, k;
    cin >> size >> value >> x >> y >> m >> k;
    vector<int64_t> sums(k + 1);
    int64_t result = 0;

    for (int64_t index = 1; index <= size; index++) {
        for (int64_t level = k; level > 1; level--) {
            sums[level] = (sums[level] + sums[level - 1]) % modulo;
        }

        sums[1] = (sums[1] + sums[0] + value) % modulo;
        sums[0] = (sums[0] + value) % modulo;
        result ^= sums[k] * index;
        value = (value * x + y) % m;
    }

    cout << result << '\n';
}
