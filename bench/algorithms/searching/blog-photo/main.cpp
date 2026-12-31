#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t height, width;
    cin >> height >> width;
    // The area, the height and the width.
    tuple<int64_t, int64_t, int64_t> best = {0, 0, 0};

    for (int64_t side = 1; side <= max(height, width); side *= 2) {
        int64_t across = min(width, side * 5 / 4);
        int64_t down = min(height, side * 5 / 4);

        if (side <= height && across * 5 >= side * 4) {
            best = max(best, {side * across, side, across});
        }
        if (side <= width && down * 5 >= side * 4) {
            best = max(best, {down * side, down, side});
        }
    }

    cout << get<1>(best) << ' ' << get<2>(best) << '\n';
}
