#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 777'777'777;

int main() {
    int64_t people, liars;
    cin >> people >> liars;
    vector<vector<int64_t>> none(people + 1, vector<int64_t>(people + 1));
    vector<vector<int64_t>> choose = none;

    for (int64_t row = 0; row <= people; row++) {
        choose[row][0] = 1;

        for (int64_t taken = 1; taken <= row; taken++) {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
        }
    }

    // The ways by the people who have answered and by the liars among them.
    vector<vector<int64_t>> ways = none;
    ways[0][0] = 1;

    for (int64_t answer = 1; answer <= people; answer++) {
        vector<vector<int64_t>> later = none;

        for (int64_t used = 0; used <= people; used++) {
            for (int64_t lying = 0; lying <= used; lying++) {
                int64_t own = ways[used][lying];

                for (int64_t said = 0; own != 0 && said <= people - used; said++) {
                    int64_t& goal = later[used + said][lying + (said == answer ? 0 : said)];
                    goal = (goal + own * choose[people - used][said]) % modulo;
                }
            }
        }

        ways = later;
    }

    cout << ways[people][liars] << '\n';
}
