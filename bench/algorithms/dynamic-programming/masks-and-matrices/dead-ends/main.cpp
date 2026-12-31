#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, roads, ends;
    cin >> size >> roads >> ends;
    int64_t all = 1 << size;
    vector<int64_t> links(size);
    // The trees by the set of junctions and the set of the dead ends.
    vector<vector<int64_t>> ways(all, vector<int64_t>(all));

    for (int64_t road = 0; road < roads; road++) {
        int64_t first, second;
        cin >> first >> second;
        int64_t pair = 1 << (first - 1) | 1 << (second - 1);
        links[first - 1] |= 1 << (second - 1);
        links[second - 1] |= 1 << (first - 1);
        ways[pair][pair] = 1;
    }

    for (int64_t mask = 0; mask < all - 1; mask++) {
        for (int64_t leaves = 1; leaves < all; leaves++) {
            int64_t trees = ways[mask][leaves];

            for (int64_t from = 0; trees > 0 && from < size; from++) {
                if ((mask >> from & 1) == 0) {
                    continue;
                }

                for (int64_t to = 0; to < size; to++) {
                    int64_t grown = (leaves & ~(1 << from)) | 1 << to;
                    // The new dead end has to be the last one, so each tree is built only once.
                    if ((mask >> to & 1) == 0 && (links[from] >> to & 1) == 1 && grown >> to == 1) {
                        ways[mask | 1 << to][grown] += trees;
                    }
                }
            }
        }
    }

    int64_t total = 0;

    for (int64_t leaves = 0; leaves < all; leaves++) {
        total += popcount(uint64_t(leaves)) == ends ? ways[all - 1][leaves] : 0;
    }

    cout << total << '\n';
}
