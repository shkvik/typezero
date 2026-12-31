#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t most, redJoy, blueJoy, red, blue;
    cin >> most >> redJoy >> blueJoy >> red >> blue;
    int64_t best = 0;

    for (int64_t count = 0; count <= 100'000; count++) {
        if (count * red <= most) {
            best = max(best, count * redJoy + (most - count * red) / blue * blueJoy);
        }
        if (count * blue <= most) {
            best = max(best, count * blueJoy + (most - count * blue) / red * redJoy);
        }
    }

    cout << best << '\n';
}
