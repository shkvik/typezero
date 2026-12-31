#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// Where each state of a game goes after a text; a game ends in the state 0.
using Tuple = array<int, 4>;

// The moves of the states after a win, the change of the lead and the letter where the win can not be.
struct Player {
    Tuple moves;
    int64_t sign;
    char other;
};

constexpr array<Player, 2> players = {{{{1, 0, 3, 0}, 1, 'b'}, {{2, 3, 0, 0}, -1, 'a'}}};

// The states that repeat, if the text moves each state as the tuple says.
int cycleOf(const Tuple& own) {
    int state = own[own[own[own[0]]]];
    int mask = 0;

    while ((mask >> state & 1) == 0) {
        mask |= 1 << state;
        state = own[state];
    }

    return mask;
}

int main() {
    string text;
    cin >> text;
    int64_t middle = 2 * int64_t(text.size()) + 4;
    array<int64_t, 3> answers = {};

    for (int cycle = 1; cycle < 16; cycle++) {
        // The ways by the tuple and by the lead of Alice in the games that start from the states of the
        // cycle.
        map<Tuple, vector<int64_t>> ways;
        ways[{0, 1, 2, 3}].resize(2 * middle + 1);
        ways[{0, 1, 2, 3}][middle] = 1;

        for (char letter : text) {
            map<Tuple, vector<int64_t>> later;

            for (const auto& [own, counts] : ways) {
                for (const Player& winner : players) {
                    if (letter == winner.other) {
                        continue;
                    }

                    Tuple moved;
                    int64_t gain = 0;

                    for (int start = 0; start < 4; start++) {
                        moved[start] = winner.moves[own[start]];
                        gain += moved[start] == 0 && (cycle >> start & 1) == 1 ? winner.sign : 0;
                    }

                    vector<int64_t>& row = later[moved];
                    row.resize(2 * middle + 1);

                    for (int64_t place = 0; place < ssize(counts); place++) {
                        if (counts[place] != 0) {
                            row[place + gain] = (row[place + gain] + counts[place]) % modulo;
                        }
                    }
                }
            }

            ways = later;
        }

        for (const auto& [own, counts] : ways) {
            if (cycleOf(own) != cycle) {
                continue;
            }

            for (int64_t place = 0; place < ssize(counts); place++) {
                int64_t& answer = answers[place > middle ? 0 : place == middle ? 1 : 2];
                answer = (answer + counts[place]) % modulo;
            }
        }
    }

    for (int64_t answer : answers) {
        cout << answer << '\n';
    }
}
