#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t red, blue;
    cin >> red >> blue;
    int64_t all = red + blue;
    int64_t redSide = 1;
    int64_t blueSide = 1;
    int64_t least = 0;

    for (int64_t side = 1; side * side <= all; side++) {
        if (red % side == 0) {
            redSide = side;
        }
        if (blue % side == 0) {
            blueSide = side;
        }

        int64_t other = all / side;

        if (all % side == 0 && (red <= other * redSide || blue <= other * blueSide)) {
            least = 2 * (side + other);
        }
    }

    cout << least << '\n';
}
