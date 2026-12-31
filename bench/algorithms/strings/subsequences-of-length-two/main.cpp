#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, moves;
    string text, pair;
    cin >> size >> moves >> text >> pair;
    char first = pair[0];
    char second = pair[1];

    if (first == second) {
        int64_t count = min(size, ranges::count(text, first) + moves);
        cout << count * (count - 1) / 2 << '\n';

        return 0;
    }

    vector<vector<int64_t>> states(moves + 2, vector<int64_t>(size + 2, -1));
    states[0][0] = 0;

    for (char letter : text) {
        vector<vector<int64_t>> following = states;
        int64_t toFirst = letter == first ? 0 : 1;
        int64_t toSecond = letter == second ? 0 : 1;
        auto raise = [&](int64_t used, int64_t firsts, int64_t value) {
            following[used][firsts] = max(following[used][firsts], value);
        };

        for (int64_t used = 0; used <= moves; used++) {
            for (int64_t firsts = 0; firsts <= size; firsts++) {
                int64_t own = states[used][firsts];

                if (own >= 0) {
                    raise(used + toFirst, firsts + 1, own);
                    raise(used + toSecond, firsts, own + firsts);
                }
            }
        }

        states = move(following);
    }

    int64_t best = 0;

    for (int64_t used = 0; used <= moves; used++) {
        best = max(best, ranges::max(states[used]));
    }

    cout << best << '\n';
}
