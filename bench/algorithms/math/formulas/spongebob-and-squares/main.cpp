#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t squares;
    cin >> squares;
    vector<pair<int64_t, int64_t>> tables;

    for (int64_t rows = 1;; rows++) {
        int64_t own = rows * (rows + 1) * (2 * rows + 1) / 6;

        if (own > squares) {
            break;
        }

        int64_t step = rows * (rows + 1) / 2;

        if ((squares - own) % step == 0) {
            tables.emplace_back(rows, rows + (squares - own) / step);
        }
    }

    for (int64_t index = ssize(tables) - 1; index >= 0; index--) {
        auto [rows, columns] = tables[index];

        if (rows != columns) {
            tables.emplace_back(columns, rows);
        }
    }

    cout << tables.size() << '\n';

    for (auto [rows, columns] : tables) {
        cout << rows << ' ' << columns << '\n';
    }
}
