#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t farCost = 100;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    // The fewest variables by the set of numbers that are kept.
    vector<int64_t> costs(1 << size, farCost);
    costs[1] = 1;

    for (int64_t step = 1; step < size; step++) {
        // The pairs of the earlier numbers that give this one.
        vector<int64_t> pairs;

        for (int64_t one = 0; one < step; one++) {
            for (int64_t other = one; other < step; other++) {
                if (numbers[one] + numbers[other] == numbers[step]) {
                    pairs.push_back(1 << one | 1 << other);
                }
            }
        }

        int64_t bit = 1 << (step - 1);

        for (int64_t mask = bit; mask < 2 * bit; mask++) {
            int64_t cost = costs[mask];
            if (cost == farCost ||
                ranges::none_of(pairs, [&](int64_t pair) { return (mask & pair) == pair; })) {
                continue;
            }

            int64_t whole = mask | 2 * bit;
            costs[whole] = min(costs[whole], max<int64_t>(cost, popcount(uint64_t(mask)) + 1));

            for (int64_t rest = mask; rest > 0; rest &= rest - 1) {
                int64_t fewer = whole ^ (rest & -rest);
                costs[fewer] = min(costs[fewer], cost);
            }
        }
    }

    int64_t best = *min_element(costs.begin() + (1 << (size - 1)), costs.end());
    cout << (best == farCost ? -1 : best) << '\n';
}
