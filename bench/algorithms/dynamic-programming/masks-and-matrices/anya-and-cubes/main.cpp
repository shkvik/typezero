#include "../../../shared/shared.hpp"

using namespace std;

constexpr int width = 27;

struct Search {
    int64_t size;
    int64_t stickers;
    int64_t goal;
    vector<int64_t> cubes;
    // The ways of the first half by the sum and the number of stickers.
    unordered_map<int64_t, array<int64_t, width>> ways;

    int64_t factorial(int64_t value) const {
        if (value > 18) {
            return goal + 1;
        }

        int64_t product = 1;

        for (int64_t factor = 2; factor <= value; factor++) {
            product *= factor;
        }

        return product;
    }

    void collect(int64_t index, int64_t sum, int64_t used) {
        if (sum > goal || used > stickers) {
            return;
        }
        if (index == size / 2) {
            ways[sum][used]++;

            return;
        }

        collect(index + 1, sum, used);
        collect(index + 1, sum + cubes[index], used);
        collect(index + 1, sum + factorial(cubes[index]), used + 1);
    }

    int64_t found(int64_t index, int64_t sum, int64_t used) const {
        if (sum > goal || used > stickers) {
            return 0;
        }
        if (index == size) {
            auto rest = ways.find(goal - sum);

            return rest == ways.end() ? 0 : rest->second[stickers - used];
        }

        return found(index + 1, sum, used) + found(index + 1, sum + cubes[index], used) +
               found(index + 1, sum + factorial(cubes[index]), used + 1);
    }
};

int main() {
    Search own;
    cin >> own.size >> own.stickers >> own.goal;
    own.cubes = readInts(own.size);
    own.collect(0, 0, 0);

    for (auto& [sum, ways] : own.ways) {
        partial_sum(ways.begin(), ways.end(), ways.begin());
    }

    cout << own.found(own.size / 2, 0, 0) << '\n';
}
