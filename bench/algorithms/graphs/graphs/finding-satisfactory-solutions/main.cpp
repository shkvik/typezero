#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The lengths of the cycles and how many cycles have each.
map<int64_t, int64_t> cyclesOf(const vector<int64_t>& items) {
    map<int64_t, int64_t> kinds;
    vector<bool> visited(items.size());

    for (size_t agent = 0; agent < items.size(); agent++) {
        int64_t length = 0;

        for (size_t own = agent; !visited[own]; own = items[own] - 1) {
            visited[own] = true;
            length++;
        }
        if (length > 0) {
            kinds[length]++;
        }
    }

    return kinds;
}

// How many cycles of each length the state has.
vector<int64_t> countsOf(const map<int64_t, int64_t>& kinds, int64_t state) {
    vector<int64_t> counts;

    for (auto [length, most] : kinds) {
        counts.push_back(state % (most + 1));
        state /= most + 1;
    }

    return counts;
}

int main() {
    int64_t agents;
    cin >> agents;
    map<int64_t, int64_t> kinds = cyclesOf(readInts(agents));
    Factorials factorials(agents, modulo);
    int64_t states = 1;

    for (auto [length, most] : kinds) {
        states *= most + 1;
    }

    vector<int64_t> weights(agents + 1);

    for (int64_t near = 0; near <= agents; near++) {
        for (int64_t better = 0; better <= min(near, agents - 1); better++) {
            int64_t orders = factorials.of(better) * factorials.of(agents - 1 - better) % modulo;
            weights[near] = (weights[near] + factorials.choose(near, better) * orders) % modulo;
        }
    }

    vector<vector<int64_t>> all;

    for (int64_t state = 0; state < states; state++) {
        all.push_back(countsOf(kinds, state));
    }

    vector<int64_t> ways = {1};

    for (int64_t state = 1; state < states; state++) {
        const vector<int64_t>& own = all[state];
        int64_t sum = 0;

        for (int64_t part = 1; part <= state; part++) {
            const vector<int64_t>& taken = all[part];
            int64_t chosen = 1;
            int64_t cycles = 0;
            int64_t size = 0;
            int64_t rest = 0;
            size_t index = 0;

            for (auto [length, most] : kinds) {
                // There are 0 ways to take more cycles than the state has.
                chosen = chosen * factorials.choose(own[index], taken[index]) % modulo;
                cycles += taken[index];
                size += taken[index] * length;
                rest += (own[index] - taken[index]) * length;
                index++;
            }
            if (chosen == 0) {
                continue;
            }

            int64_t term = chosen * power(weights[rest], size, modulo) % modulo * ways[state - part] % modulo;
            sum += cycles % 2 == 1 ? term : modulo - term;
        }

        ways.push_back(sum % modulo);
    }

    cout << ways[states - 1] << '\n';
}
