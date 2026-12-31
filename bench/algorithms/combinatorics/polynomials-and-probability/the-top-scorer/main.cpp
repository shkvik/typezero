#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The ways to give a total to some players so that everyone is below the bound.
int64_t below(const Factorials& factorials, int64_t total, int64_t players, int64_t bound) {
    if (players == 0) {
        return total == 0 ? 1 : 0;
    }

    int64_t ways = 0;

    for (int64_t over = 0; over <= players && over * bound <= total; over++) {
        int64_t rest = total - over * bound + players - 1;
        int64_t term = factorials.choose(players, over) * factorials.choose(rest, players - 1) % modulo;
        ways += over % 2 == 0 ? term : modulo - term;
    }

    return ways % modulo;
}

int main() {
    int64_t players, sum, least;
    cin >> players >> sum >> least;
    Factorials factorials(sum + players + 1, modulo);
    int64_t wins = 0;

    for (int64_t score = least; score <= sum; score++) {
        for (int64_t top = 1; top <= players && top * score <= sum; top++) {
            int64_t ways = below(factorials, sum - top * score, players - top, score);
            int64_t share = factorials.choose(players - 1, top - 1) * power(top, modulo - 2, modulo) % modulo;
            wins = (wins + ways * share) % modulo;
        }
    }

    int64_t all = factorials.choose(sum - least + players - 1, players - 1);
    cout << wins * power(all, modulo - 2, modulo) % modulo << '\n';
}
