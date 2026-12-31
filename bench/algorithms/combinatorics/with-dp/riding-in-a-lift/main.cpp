#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t floors, start, secret, trips;
    cin >> floors >> start >> secret >> trips;
    vector<int64_t> ways(floors + 1);
    ways[start] = 1;

    for (int64_t trip = 0; trip < trips; trip++) {
        vector<int64_t> sums(floors + 1);
        vector<int64_t> later(floors + 1);

        for (int64_t level = 1; level <= floors; level++) {
            sums[level] = (sums[level - 1] + ways[level]) % modulo;
        }

        for (int64_t level = 1; level <= floors; level++) {
            if (level == secret) {
                continue;
            }

            int64_t low = level < secret ? 0 : (level + secret) / 2;
            int64_t high = level < secret ? (level + secret - 1) / 2 : floors;
            later[level] = (sums[high] - sums[low] - ways[level] + 2 * modulo) % modulo;
        }

        ways = later;
    }

    cout << sumOf(ways) % modulo << '\n';
}
