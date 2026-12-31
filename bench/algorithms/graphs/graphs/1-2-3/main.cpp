#include "../../../shared/shared.hpp"

using namespace std;

// Where a pair of choices leads in some games and how many points both players get there.
struct Jump {
    int64_t goal;
    int64_t first;
    int64_t second;
};

int64_t wins(int64_t own, int64_t other) {
    return (own + 3 - other) % 3 == 1 ? 1 : 0;
}

int main() {
    int64_t games, a, b;
    cin >> games >> a >> b;
    vector<int64_t> choices = readInts(18);
    vector<Jump> jumps;

    for (int64_t state = 0; state < 9; state++) {
        int64_t goal = (choices[state] - 1) * 3 + choices[state + 9] - 1;
        jumps.push_back({goal, wins(state / 3, state % 3), wins(state % 3, state / 3)});
    }

    int64_t state = (a - 1) * 3 + b - 1;
    int64_t first = 0;
    int64_t second = 0;

    for (int64_t left = games; left > 0; left /= 2) {
        if (left % 2 == 1) {
            first += jumps[state].first;
            second += jumps[state].second;
            state = jumps[state].goal;
        }

        vector<Jump> twice;

        for (const Jump& own : jumps) {
            const Jump& later = jumps[own.goal];
            twice.push_back({later.goal, own.first + later.first, own.second + later.second});
        }

        jumps = twice;
    }

    cout << first << ' ' << second << '\n';
}
