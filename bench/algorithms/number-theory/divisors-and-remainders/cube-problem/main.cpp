#include "../../../shared/shared.hpp"

using namespace std;

int64_t waysFor(int64_t volume) {
    constexpr array<int64_t, 3> orders = {6, 3, 1};
    int64_t ways = 0;

    for (int64_t x = 2; x * x * x <= volume; x++) {
        if (volume % x != 0) {
            continue;
        }

        int64_t rest = volume / x;
        int64_t y = int64_t(sqrt(double(rest))) + 1;

        while (y * y > rest) {
            y--;
        }

        for (; y >= x && rest / y < x + y; y--) {
            int64_t z = rest / y;

            if (rest % y == 0 && (x + y + z) % 2 == 0) {
                ways += orders[(x == y ? 1 : 0) + (y == z ? 1 : 0)];
            }
        }
    }

    return ways;
}

int main() {
    int64_t missing;
    cin >> missing;
    cout << (missing % 3 == 0 ? waysFor(missing / 3) : 0) << '\n';
}
