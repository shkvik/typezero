#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t slope, height;
    cin >> slope >> height;
    int64_t best = 0;

    for (int64_t y = 0; y <= height; y++) {
        int64_t x = slope * (height - y);
        best = max(best, (x + 1) * (y + 1) * (x + y) / 2);
    }

    cout << best << '\n';
}
