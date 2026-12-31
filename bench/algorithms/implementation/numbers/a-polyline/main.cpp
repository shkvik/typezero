#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t order, rest;
    cin >> order >> rest;
    int64_t x = 0;
    int64_t y = 0;
    int64_t side = 1;

    for (int64_t level = 0; level < order; level++) {
        int64_t right = rest / 2 % 2;
        int64_t up = (rest ^ right) & 1;

        if (up == 0) {
            if (right == 1) {
                x = side - 1 - x;
                y = side - 1 - y;
            }

            swap(x, y);
        }

        x += side * right;
        y += side * up;
        rest /= 4;
        side *= 2;
    }

    cout << x << ' ' << y << '\n';
}
