#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string bits;
    cin >> bits;
    int64_t noughts = ranges::count(bits, '0');
    int64_t goal = noughts * (int64_t(bits.size()) - noughts) / 2;
    // The changed letters by the count of noughts and by the pairs of a nought before a one.
    vector<vector<int64_t>> costs(noughts + 1, vector<int64_t>(goal + 1, 1000));
    costs[0][0] = 0;

    for (char bit : bits) {
        vector<vector<int64_t>> later(noughts + 1, vector<int64_t>(goal + 1, 1000));

        for (int64_t taken = 0; taken <= noughts; taken++) {
            for (int64_t pairs = 0; pairs <= goal; pairs++) {
                int64_t cost = costs[taken][pairs];

                if (taken < noughts) {
                    later[taken + 1][pairs] = min(later[taken + 1][pairs], cost + (bit == '1' ? 1 : 0));
                }
                if (pairs + taken <= goal) {
                    later[taken][pairs + taken] =
                        min(later[taken][pairs + taken], cost + (bit == '0' ? 1 : 0));
                }
            }
        }

        costs = later;
    }

    cout << costs[noughts][goal] / 2 << '\n';
}
