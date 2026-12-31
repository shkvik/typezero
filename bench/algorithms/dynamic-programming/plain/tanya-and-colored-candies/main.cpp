#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t farAway = 1'000'000;

int main() {
    int64_t size, start, wanted;
    cin >> size >> start >> wanted;
    vector<int64_t> candies = readInts(size);
    string colors;
    cin >> colors;
    vector<int64_t> order(size);
    iota(order.begin(), order.end(), 0);
    ranges::sort(order, {}, [&](int64_t box) { return candies[box]; });
    // The least time to come to a box and to have so many candies.
    vector<vector<int64_t>> times(size, vector<int64_t>(wanted + 1, farAway));
    int64_t best = farAway;

    for (int64_t box : order) {
        int64_t own = candies[box];
        times[box][min(wanted, own)] = abs(box + 1 - start);

        for (int64_t before : order) {
            if (candies[before] >= own) {
                break;
            }
            if (colors[before] == colors[box]) {
                continue;
            }

            for (int64_t sum = 0; sum <= wanted; sum++) {
                int64_t& goal = times[box][min(wanted, sum + own)];
                goal = min(goal, times[before][sum] + abs(box - before));
            }
        }

        best = min(best, times[box][wanted]);
    }

    cout << (best >= farAway ? -1 : best) << '\n';
}
