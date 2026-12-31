#include "../../shared/shared.hpp"

using namespace std;

// A state in bits: three places of 6 bits, then the marks "moved", "lifted", "thrown" and
// "holds the one after the next" of the three people.
int64_t placeOf(int64_t state, int64_t who) {
    return state >> (6 * who) & 63;
}

bool flag(int64_t state, int64_t bit) {
    return (state >> (18 + bit) & 1) == 1;
}

int64_t heldBy(int64_t state, int64_t who) {
    if (!flag(state, 3 + who) || flag(state, 6 + who)) {
        return -1;
    }

    return (who + (flag(state, 9 + who) ? 2 : 1)) % 3;
}

struct Search {
    array<int64_t, 3> moves;
    array<int64_t, 3> throws;
    vector<uint64_t> seen = vector<uint64_t>(1 << 24);
    vector<int64_t> stack;
    int64_t best = 0;

    void visit(int64_t state) {
        uint64_t bit = 1ULL << (state & 63);

        if ((seen[state >> 6] & bit) == 0) {
            seen[state >> 6] |= bit;
            stack.push_back(state);
        }
    }

    int64_t placed(int64_t state, int64_t who, int64_t place) {
        best = max(best, place);

        return (state & ~(63LL << (6 * who))) | min<int64_t>(place, 63) << (6 * who);
    }

    void explore(int64_t state) {
        array<int64_t, 3> held = {heldBy(state, 0), heldBy(state, 1), heldBy(state, 2)};

        for (int64_t who = 0; who < 3; who++) {
            if (ranges::count(held, who) > 0) {
                continue;
            }
            if (held[who] < 0) {
                move(state, who);
                lift(state, who, held);
            } else {
                hurl(state, who, held[who], held[held[who]]);
            }
        }
    }

    void move(int64_t state, int64_t who) {
        if (flag(state, who)) {
            return;
        }

        int64_t place = placeOf(state, who);

        for (int64_t goal = max<int64_t>(1, place - moves[who]); goal <= place + moves[who]; goal++) {
            if (goal != placeOf(state, (who + 1) % 3) && goal != placeOf(state, (who + 2) % 3)) {
                visit(placed(state, who, goal) | 1LL << (18 + who));
            }
        }
    }

    void lift(int64_t state, int64_t who, const array<int64_t, 3>& held) {
        if (flag(state, 3 + who)) {
            return;
        }

        int64_t place = placeOf(state, who);

        for (int64_t turn = 1; turn <= 2; turn++) {
            int64_t other = (who + turn) % 3;

            if (abs(placeOf(state, other) - place) != 1 || ranges::count(held, other) > 0) {
                continue;
            }

            int64_t lifted = placed(state | 1LL << (21 + who) | (turn - 1) << (27 + who), other, place);
            visit(held[other] < 0 ? lifted : placed(lifted, held[other], place));
        }
    }

    void hurl(int64_t state, int64_t who, int64_t load, int64_t second) {
        int64_t place = placeOf(state, who);
        int64_t third = 3 - who - load;

        for (int64_t goal = max<int64_t>(1, place - throws[who]); goal <= place + throws[who]; goal++) {
            if (goal == place || (second < 0 && goal == placeOf(state, third))) {
                continue;
            }

            int64_t freed = (state | 1LL << (24 + who)) & ~(1LL << (27 + who));
            int64_t thrown = placed(freed, load, goal);
            visit(second < 0 ? thrown : placed(thrown, second, goal));
        }
    }
};

int main() {
    Search search;
    int64_t start = 0;

    for (int64_t who = 0; who < 3; who++) {
        int64_t place;
        cin >> place >> search.moves[who] >> search.throws[who];
        search.best = max(search.best, place);
        start |= place << (6 * who);
    }

    search.stack.push_back(start);

    while (!search.stack.empty()) {
        int64_t state = search.stack.back();
        search.stack.pop_back();
        search.explore(state);
    }

    cout << search.best << '\n';
}
