#include "../../shared/shared.hpp"

using namespace std;

int64_t squareAt(int64_t side, int64_t x, int64_t y) {
    if (y % side == 0) {
        return -1;
    }

    int64_t row = y / side;

    if (row < 2 || row % 2 == 1) {
        int64_t before = row < 2 ? row : 4 + (row - 3) / 2 * 3;

        return 2 * abs(x) < side ? before + 1 : -1;
    }

    return x == 0 || abs(x) >= side ? -1 : 2 + (row - 2) / 2 * 3 + (x < 0 ? 1 : 2);
}

int main() {
    int64_t side, x, y;
    cin >> side >> x >> y;
    cout << squareAt(side, x, y) << '\n';
}
