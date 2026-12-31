#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t moves;
    cin >> moves;
    int64_t low = 0;
    int64_t high = 1'000'000'000;

    while (low < high) {
        int64_t ring = (low + high + 1) / 2;

        if (3 * ring * (ring + 1) <= moves) {
            low = ring;
        } else {
            high = ring - 1;
        }
    }

    int64_t ring = low + 1;
    int64_t left = moves - 3 * low * (low + 1);
    int64_t x = 2 * low;
    int64_t y = 0;
    vector<array<int64_t, 3>> legs = {
        {1, 2, 1},     {-1, 2, ring - 1}, {-2, 0, ring}, {-1, -2, ring},
        {1, -2, ring}, {2, 0, ring},      {1, 2, ring},
    };

    for (auto [dx, dy, steps] : legs) {
        int64_t taken = min(steps, left);
        x += dx * taken;
        y += dy * taken;
        left -= taken;
    }

    cout << x << ' ' << y << '\n';
}
