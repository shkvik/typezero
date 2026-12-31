#include "../../../shared/shared.hpp"

using namespace std;

int64_t chessmen(int64_t rows, int64_t columns) {
    if (rows == 1) {
        return columns / 6 * 6 + 2 * max<int64_t>(0, columns % 6 - 3);
    }
    if (rows == 2 && columns == 2) {
        return 0;
    }
    if (rows == 2 && (columns == 3 || columns == 7)) {
        return 2 * columns - 2;
    }

    return rows * columns / 2 * 2;
}

int main() {
    int64_t first, second;
    cin >> first >> second;
    cout << chessmen(min(first, second), max(first, second)) << '\n';
}
