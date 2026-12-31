#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, most;
    cin >> size >> most;
    // The permutations that move all of some numbers, by the number of swaps they need.
    vector<vector<int64_t>> moved(2 * most + 1, vector<int64_t>(most + 1));
    vector<int64_t> choices = {1};
    moved[0][0] = 1;

    for (int64_t own = 1; own <= 2 * most; own++) {
        int64_t ways = choices.back() * max<int64_t>(0, size - own + 1) % modulo;
        choices.push_back(ways * power(own, modulo - 2, modulo) % modulo);

        for (int64_t swaps = 1; swaps <= most; swaps++) {
            int64_t paired = own >= 2 ? moved[own - 2][swaps - 1] : 0;
            moved[own][swaps] = (own - 1) * ((moved[own - 1][swaps - 1] + paired) % modulo) % modulo;
        }
    }

    vector<int64_t> exact;

    for (int64_t swaps = 0; swaps <= most; swaps++) {
        int64_t total = at(exact, swaps - 2);

        for (int64_t own = 0; own <= 2 * most; own++) {
            total = (total + choices[own] * moved[own][swaps]) % modulo;
        }

        exact.push_back(total);

        if (swaps > 0) {
            cout << total << ' ';
        }
    }
}
