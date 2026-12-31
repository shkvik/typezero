#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    array<int64_t, 3> counts = {};

    for (int64_t dice = 1; dice <= 6; dice++) {
        int64_t lead = abs(dice - second) - abs(dice - first);
        counts[lead > 0 ? 0 : lead == 0 ? 1 : 2]++;
    }

    cout << counts[0] << ' ' << counts[1] << ' ' << counts[2] << '\n';
}
