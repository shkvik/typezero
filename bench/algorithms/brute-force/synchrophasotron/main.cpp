#include "../../shared/shared.hpp"

using namespace std;

struct Pipe {
    int64_t least;
    int64_t most;
    int64_t active;
};

using States = unordered_map<int64_t, int64_t>;

void pour(const vector<vector<Pipe>>& pipes, int64_t from, int64_t to, int64_t left, int64_t code,
          int64_t paid, States& goals) {
    if (to == ssize(pipes)) {
        if (left == 0 || from == 0) {
            goals[code] = max(goals[code], paid);
        }

        return;
    }

    const Pipe& pipe = pipes[from][to];

    for (int64_t flow = pipe.least; flow <= pipe.most; flow++) {
        if (from > 0 && flow > left) {
            break;
        }

        int64_t own = flow > 0 ? pipe.active + flow * flow : 0;
        pour(pipes, from, to + 1, left - flow, code + (flow << (5 * to)), paid + own, goals);
    }
}

int main() {
    int64_t nodes;
    cin >> nodes;
    vector<vector<Pipe>> pipes(nodes, vector<Pipe>(nodes));

    for (int64_t index = 0; index < nodes * (nodes - 1) / 2; index++) {
        int64_t from, to;
        cin >> from >> to;
        Pipe& pipe = pipes[from - 1][to - 1];
        cin >> pipe.least >> pipe.most >> pipe.active;
    }

    States states;
    pour(pipes, 0, 1, 0, 0, 0, states);

    for (int64_t node = 1; node + 1 < nodes; node++) {
        States next;

        for (auto [state, paid] : states) {
            int64_t amount = state >> (5 * node) & 31;
            pour(pipes, node, node + 1, amount, state - (amount << (5 * node)), paid, next);
        }

        states = move(next);
    }

    int64_t fuel = -1;
    int64_t sum = -1;

    for (auto [state, paid] : states) {
        int64_t amount = state >> (5 * (nodes - 1));

        if (fuel < 0 || amount < fuel || (amount == fuel && paid > sum)) {
            fuel = amount;
            sum = paid;
        }
    }

    cout << fuel << ' ' << sum << '\n';
}
