#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t n, m, i, j, a, b;
    cin >> n >> m >> i >> j >> a >> b;
    int64_t best = INT64_MAX;

    if ((i == 1 || i == n) && (j == 1 || j == m)) {
        best = 0;
    } else if (a < n && b < m) {
        for (int64_t rows : {i - 1, n - i}) {
            for (int64_t columns : {j - 1, m - j}) {
                if (rows % a == 0 && columns % b == 0 && rows / a % 2 == columns / b % 2) {
                    best = min(best, max(rows / a, columns / b));
                }
            }
        }
    }

    cout << (best == INT64_MAX ? "Poor Inna and pony!" : to_string(best)) << '\n';
}
