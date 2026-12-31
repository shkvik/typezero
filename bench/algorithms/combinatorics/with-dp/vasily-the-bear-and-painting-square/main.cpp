#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr int masks = 16;
constexpr int64_t layer = 12;

// The ways by the covered sides and the number of moves.
using Table = vector<vector<int64_t>>;

Table emptyTable(int64_t moves) {
    return Table(masks, vector<int64_t>(moves + 1));
}

Table crossed(const Table& ways, const vector<pair<int, int>>& choices) {
    Table result = emptyTable(layer);

    for (int mask = 0; mask < masks; mask++) {
        for (int64_t done = 0; done <= layer; done++) {
            for (auto [sides, moves] : choices) {
                if (ways[mask][done] > 0 && done + moves <= layer) {
                    result[mask | sides][done + moves] += ways[mask][done];
                }
            }
        }
    }

    return result;
}

Table ringWays() {
    Table ways = emptyTable(layer);
    ways[0][0] = 1;

    for (int side = 0; side < 4; side++) {
        int own = 1 << side;
        int other = 1 << (side + 1) % 4;
        ways = crossed(ways, {{0, 0}, {own, 1}});
        ways = crossed(ways, {{0, 0}, {own, 1}, {other, 1}, {own | other, 1}, {own | other, 2}});
    }

    return ways;
}

Table covers() {
    constexpr array<int, 8> shapes = {1, 2, 4, 8, 3, 6, 12, 9};
    Table result = emptyTable(layer);

    for (int chosen = 0; chosen < 256; chosen++) {
        int mask = 0;
        bool isRight = true;

        for (int index = 0; index < 8; index++) {
            if ((chosen >> index & 1) == 1) {
                isRight = isRight && (mask & shapes[index]) == 0;
                mask |= shapes[index];
            }
        }
        if (isRight) {
            result[mask][popcount(unsigned(chosen))]++;
        }
    }

    return result;
}

Table grown(const Table& states, const Table& ways, bool isApart) {
    int64_t moves = ssize(states[0]) - 1;
    Table result = emptyTable(moves);

    for (int mask = 0; mask < masks; mask++) {
        for (int64_t done = 0; done <= moves; done++) {
            int64_t own = states[mask][done];

            for (int extra = 0; extra < masks; extra++) {
                if (own == 0 || (isApart && (mask & extra) != 0)) {
                    continue;
                }

                vector<int64_t>& goal = result[mask | extra];

                for (int64_t more = 0; more <= min(layer, moves - done); more++) {
                    goal[done + more] = (goal[done + more] + own * ways[extra][more]) % modulo;
                }
            }
        }
    }

    return result;
}

int main() {
    int64_t levels, moves;
    cin >> levels >> moves;
    Table start = emptyTable(moves);
    start[0][0] = 1;
    Table rings = ringWays();
    Table cover = covers();
    Table states = grown(start, cover, true);

    for (int64_t level = 0; level < levels; level++) {
        states = grown(grown(states, rings, false), cover, true);
    }

    int64_t answer = 0;

    for (const vector<int64_t>& row : states) {
        answer += row[moves];
    }

    for (int64_t factor = 1; factor <= moves; factor++) {
        answer = answer % modulo * factor;
    }

    cout << answer % modulo << '\n';
}
