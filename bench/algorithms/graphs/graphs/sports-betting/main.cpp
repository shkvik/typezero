#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The chance of each team to win against all the teams of each set.
vector<vector<int64_t>> chances(const vector<int64_t>& strengths) {
    unsigned all = 1u << strengths.size();
    vector<vector<int64_t>> wins;

    for (int64_t own : strengths) {
        vector<int64_t> row(all, 1);

        for (unsigned mask = 1; mask < all; mask++) {
            int last = countr_zero(mask);
            unsigned rest = mask & (mask - 1);
            row[mask] = rest == 0 ? own * power(own + strengths[last], modulo - 2, modulo) % modulo
                                  : row[1u << last] * row[rest] % modulo;
        }

        wins.push_back(row);
    }

    return wins;
}

int64_t beats(const vector<vector<int64_t>>& wins, unsigned winners, unsigned losers) {
    int64_t chance = 1;

    for (size_t team = 0; team < wins.size(); team++) {
        if ((winners >> team & 1) == 1) {
            chance = chance * wins[team][losers] % modulo;
        }
    }

    return chance;
}

int main() {
    int64_t teams;
    cin >> teams;
    vector<vector<int64_t>> wins = chances(readInts(teams));
    unsigned all = 1u << teams;
    vector<int64_t> strong(all);
    int64_t expected = 0;

    for (unsigned mask = 1; mask < all; mask++) {
        int64_t weak = 0;

        for (unsigned part = (mask - 1) & mask; part > 0; part = (part - 1) & mask) {
            weak = (weak + strong[part] * beats(wins, part, mask ^ part)) % modulo;
        }

        strong[mask] = (modulo + 1 - weak) % modulo;
        int64_t chance = strong[mask] * beats(wins, mask, all - 1 - mask) % modulo;
        expected = (expected + chance * popcount(mask)) % modulo;
    }

    cout << expected << '\n';
}
