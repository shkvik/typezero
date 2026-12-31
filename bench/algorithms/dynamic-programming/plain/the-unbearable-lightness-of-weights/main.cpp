#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    map<int64_t, int64_t> amounts;

    for (int64_t mass : readInts(size)) {
        amounts[mass]++;
    }
    if (amounts.size() <= 2) {
        cout << size << '\n';

        return 0;
    }

    // The sets of so many weights with such a sum; two are the same as many.
    int64_t most = 100 * size;
    vector<vector<int64_t>> ways(size + 1, vector<int64_t>(most + 1));
    ways[0][0] = 1;

    for (const auto& [mass, amount] : amounts) {
        for (int64_t taken = size; taken >= 1; taken--) {
            for (int64_t sum = most; sum >= mass; sum--) {
                int64_t total = ways[taken][sum];
                for (int64_t same = 1; same <= min(amount, taken) && same * mass <= sum && total < 2;
                     same++) {
                    total += ways[taken - same][sum - same * mass];
                }

                ways[taken][sum] = min<int64_t>(2, total);
            }
        }
    }

    int64_t best = 0;

    for (const auto& [mass, amount] : amounts) {
        for (int64_t taken = 1; taken <= amount; taken++) {
            if (ways[taken][taken * mass] == 1) {
                best = max(best, taken);
            }
        }
    }

    cout << best << '\n';
}
