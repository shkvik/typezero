#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<vector<int64_t>> rows;

    for (int row = 0; row < 5; row++) {
        rows.push_back(readInts(5));
    }

    vector<int> order = {0, 1, 2, 3, 4};
    int64_t best = 0;

    do {
        auto both = [&](int one, int other) {
            return rows[order[one]][order[other]] + rows[order[other]][order[one]];
        };

        best = max(best, both(0, 1) + both(1, 2) + 2 * both(2, 3) + 2 * both(3, 4));
    } while (next_permutation(order.begin(), order.end()));
    cout << best << '\n';
}
