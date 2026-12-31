#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t squares, most, percent;
    cin >> squares >> most >> percent;
    int64_t left = squares * most * percent / 100;

    for (int64_t index = 0; index < squares; index++) {
        int64_t own = min(most, left);
        cout << own << ' ';
        left -= own;
    }
}
