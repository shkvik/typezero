#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t red, green, blue;
    cin >> red >> green >> blue;
    int64_t best = 0;

    for (int64_t mixed = 0; mixed <= 2 && mixed <= min({red, green, blue}); mixed++) {
        best = max(best, mixed + (red - mixed) / 3 + (green - mixed) / 3 + (blue - mixed) / 3);
    }

    cout << best << '\n';
}
