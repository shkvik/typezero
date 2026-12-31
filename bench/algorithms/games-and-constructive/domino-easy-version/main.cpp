#include "../../shared/shared.hpp"

using namespace std;

bool isPossible(int64_t rows, int64_t columns, int64_t across) {
    if (rows % 2 == 1) {
        int64_t rest = across - columns / 2;

        return rest >= 0 && rest % 2 == 0;
    }
    if (columns % 2 == 1) {
        return isPossible(columns, rows, rows * columns / 2 - across);
    }

    return across % 2 == 0;
}

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t rows, columns, across;
        cin >> rows >> columns >> across;
        cout << (isPossible(rows, columns, across) ? "YES" : "NO") << '\n';
    }
}
