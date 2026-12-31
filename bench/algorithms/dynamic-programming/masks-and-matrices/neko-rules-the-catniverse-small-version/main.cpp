#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t planets, visits, reach;
    cin >> planets >> visits >> reach;
    int64_t masks = 1 << reach;
    vector<vector<int64_t>> ways(visits + 1, vector<int64_t>(masks));
    ways[0][0] = 1;

    for (int64_t planet = 0; planet < planets; planet++) {
        vector<vector<int64_t>> later(visits + 1, vector<int64_t>(masks));

        for (int64_t taken = 0; taken <= visits; taken++) {
            for (int64_t mask = 0; mask < masks; mask++) {
                int64_t own = ways[taken][mask];
                int64_t moved = mask << 1 & (masks - 1);
                later[taken][moved] = (later[taken][moved] + own) % modulo;

                if (taken < visits) {
                    int64_t& goal = later[taken + 1][moved | 1];
                    goal = (goal + own * (popcount(uint64_t(mask)) + 1)) % modulo;
                }
            }
        }

        ways = later;
    }

    cout << sumOf(ways[visits]) % modulo << '\n';
}
