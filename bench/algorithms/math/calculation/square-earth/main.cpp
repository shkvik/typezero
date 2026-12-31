#include "../../../shared/shared.hpp"

using namespace std;

int64_t place(int64_t side, int64_t x, int64_t y) {
    if (y == 0) {
        return x;
    }
    if (x == side) {
        return side + y;
    }

    return y == side ? 3 * side - x : 4 * side - y;
}

int main() {
    int64_t side, x1, y1, x2, y2;
    cin >> side >> x1 >> y1 >> x2 >> y2;
    int64_t distance = abs(place(side, x1, y1) - place(side, x2, y2));
    cout << min(distance, 4 * side - distance) << '\n';
}
