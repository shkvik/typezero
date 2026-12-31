#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x1, x2, low, high;
    cin >> x1 >> x2 >> low >> high;
    int64_t turn = 1;
    // The moves are turned so that the longer ones go forward.
    if (high < 0) {
        turn = -1;
        low = exchange(high, -low) * -1;
    }

    int64_t gap = (x2 - x1) * turn;

    if (gap >= low && gap <= high) {
        cout << "FIRST\n" << x2 << '\n';

        return 0;
    }
    if (low <= 0 || gap < 0) {
        cout << "DRAW\n";

        return 0;
    }

    int64_t rest = gap % (low + high);

    if (rest == 0) {
        cout << "SECOND\n";
    } else if (rest >= low && rest <= high) {
        cout << "FIRST\n" << x1 + rest * turn << '\n';
    } else {
        cout << "DRAW\n";
    }
}
