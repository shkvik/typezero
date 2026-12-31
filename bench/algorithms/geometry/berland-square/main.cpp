#include "../../shared/shared.hpp"

using namespace std;

// The points where the circles of one center meet the others, and the circles that meet none.
pair<int64_t, int64_t> meet(int64_t gap, int64_t own, int64_t others) {
    int64_t points = 0;
    int64_t alone = 0;

    for (int64_t radius = 1; radius <= own; radius++) {
        int64_t nearest = abs(gap - radius);
        int64_t farthest = gap + radius;
        int64_t from = max<int64_t>(1, nearest);
        int64_t to = min(others, farthest);

        if (from > to) {
            alone++;
            continue;
        }

        points += 2 * (to - from + 1) - (from == nearest ? 1 : 0) - (to == farthest ? 1 : 0);
    }

    return {points, alone};
}

int main() {
    int64_t first, x1, second, x2;
    cin >> first >> x1 >> second >> x2;
    auto [points, alone] = meet(abs(x1 - x2), first, second);
    int64_t others = meet(abs(x1 - x2), second, first).second;
    cout << points + alone + others + (alone < first ? 1 : 0) + 1 << '\n';
}
