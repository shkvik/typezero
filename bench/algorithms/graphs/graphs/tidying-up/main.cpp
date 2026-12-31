#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1000;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    vector<int64_t> shoes = readInts(rows * columns);
    // The least changes by the set of the taken places among the next ones, one for each column.
    vector<int64_t> costs(1 << columns, far);
    costs[0] = 0;

    for (int64_t cell = 0; cell < ssize(shoes); cell++) {
        int64_t column = cell % columns;
        int64_t bit = 1 << column;
        vector<int64_t> later(costs.size(), far);

        for (int64_t mask = 0; mask < ssize(costs); mask++) {
            if (costs[mask] == far) {
                continue;
            }
            if ((mask & bit) != 0) {
                later[mask ^ bit] = min(later[mask ^ bit], costs[mask]);
                continue;
            }
            if (cell + columns < ssize(shoes)) {
                int64_t own = costs[mask] + (shoes[cell + columns] == shoes[cell] ? 0 : 1);
                later[mask | bit] = min(later[mask | bit], own);
            }
            if (column + 1 < columns && (mask & 2 * bit) == 0) {
                int64_t own = costs[mask] + (shoes[cell + 1] == shoes[cell] ? 0 : 1);
                later[mask | 2 * bit] = min(later[mask | 2 * bit], own);
            }
        }

        costs = later;
    }

    cout << costs[0] << '\n';
}
