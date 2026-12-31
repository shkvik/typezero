#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t large, small;
    cin >> large >> small;
    array<int64_t, 3> sides = {small, small, small};
    int64_t seconds = 0;

    while (sides[0] < large) {
        sides = {sides[1], sides[2], min(large, sides[1] + sides[2] - 1)};
        seconds++;
    }

    cout << seconds << '\n';
}
