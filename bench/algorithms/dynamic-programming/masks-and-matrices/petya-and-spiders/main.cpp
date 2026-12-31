#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t masks = 1 << min(first, second);
    // The fewest cells with spiders by the cells of the last two rows.
    vector<vector<int64_t>> costs(masks, vector<int64_t>(masks, 1000));

    for (int64_t mask = 0; mask < masks; mask++) {
        costs[0][mask] = popcount(uint64_t(mask));
    }

    for (int64_t row = 0; row < max(first, second); row++) {
        vector<vector<int64_t>> later(masks, vector<int64_t>(masks, 1000));

        for (int64_t above = 0; above < masks; above++) {
            for (int64_t own = 0; own < masks; own++) {
                int64_t near = above | own | own << 1 | own >> 1;

                for (int64_t below = 0; below < masks; below++) {
                    if (((near | below) & (masks - 1)) == masks - 1) {
                        int64_t sum = costs[above][own] + popcount(uint64_t(below));
                        later[own][below] = min(later[own][below], sum);
                    }
                }
            }
        }

        costs = later;
    }

    int64_t best = 1000;

    for (const vector<int64_t>& row : costs) {
        best = min(best, row[0]);
    }

    cout << first * second - best << '\n';
}
