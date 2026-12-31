#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, x, y;
    cin >> size >> x >> y;
    int64_t period = x + y;
    int64_t full = (1 << max(x, y)) - 1;
    int64_t blocked = 1 << (x - 1) | 1 << (y - 1);
    // The best set of a period by the last numbers of it; -1 if it can not be.
    vector<int64_t> best(full + 1, -1);
    vector<int64_t> later(full + 1);
    best[0] = 0;

    for (int64_t place = 0; place < period; place++) {
        int64_t gain = size / period + (place < size % period ? 1 : 0);
        ranges::fill(later, -1);

        for (int64_t mask = 0; mask <= full; mask++) {
            if (best[mask] < 0) {
                continue;
            }

            int64_t moved = mask << 1 & full;
            later[moved] = max(later[moved], best[mask]);

            if ((mask & blocked) == 0) {
                later[moved | 1] = max(later[moved | 1], best[mask] + gain);
            }
        }

        swap(best, later);
    }

    cout << ranges::max(best) << '\n';
}
