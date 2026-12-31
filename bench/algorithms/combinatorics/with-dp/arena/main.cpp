#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t heroes, health;
    cin >> heroes >> health;
    Factorials factorials(heroes, modulo);
    vector<vector<int64_t>> ways(heroes + 1, vector<int64_t>(health + 1));
    ranges::fill(ways[0], 1);

    for (int64_t alive = 2; alive <= heroes; alive++) {
        int64_t hits = alive - 1;
        vector<int64_t> deaths;

        for (int64_t rest = 0; rest <= alive; rest++) {
            deaths.push_back(factorials.choose(alive, rest) * power(hits, alive - rest, modulo) % modulo);
        }

        for (int64_t most = 1; most <= health; most++) {
            if (most <= hits) {
                ways[alive][most] = power(most, alive, modulo);
                continue;
            }

            int64_t sum = 0;

            for (int64_t rest = 0; rest <= alive; rest++) {
                sum = (sum + deaths[rest] * ways[rest][most - hits]) % modulo;
            }

            ways[alive][most] = sum;
        }
    }

    cout << ways[heroes][health] << '\n';
}
