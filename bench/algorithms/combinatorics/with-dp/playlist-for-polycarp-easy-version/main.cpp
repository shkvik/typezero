#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t songs, total;
    cin >> songs >> total;
    vector<pair<int64_t, int64_t>> list(songs);

    for (auto& [time, genre] : list) {
        cin >> time >> genre;
    }

    vector<array<int64_t, 4>> ways(1 << songs);
    ways[0][0] = 1;
    int64_t answer = 0;

    for (int64_t mask = 0; mask < 1 << songs; mask++) {
        int64_t time = 0;

        for (int64_t index = 0; index < songs; index++) {
            time += (mask >> index & 1) * list[index].first;
        }

        for (int64_t last = 0; last < 4; last++) {
            int64_t own = ways[mask][last] % modulo;
            answer += time == total ? own : 0;

            for (int64_t index = 0; index < songs; index++) {
                int64_t genre = list[index].second;

                if ((mask >> index & 1) == 0 && genre != last) {
                    ways[mask | 1 << index][genre] += own;
                }
            }
        }
    }

    cout << answer % modulo << '\n';
}
