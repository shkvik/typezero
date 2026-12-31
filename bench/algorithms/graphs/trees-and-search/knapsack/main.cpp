#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t block = 840;

int main() {
    int64_t limit;
    cin >> limit;
    // The most whole blocks of one weight that are left for each sum of the others.
    vector<int64_t> most(block * 8 + 1, -1);
    most[0] = 0;

    for (int64_t weight = 1; weight <= 8; weight++) {
        int64_t own;
        cin >> own;
        int64_t whole = block / weight;
        vector<int64_t> later(most.size(), -1);

        for (int64_t sum = 0; sum < ssize(most); sum++) {
            if (most[sum] < 0) {
                continue;
            }

            for (int64_t taken = 0; taken < whole && taken <= own; taken++) {
                int64_t& cell = later[sum + taken * weight];
                cell = max(cell, most[sum] + (own - taken) / whole);
            }
        }

        most = later;
    }

    int64_t best = 0;

    for (int64_t sum = 0; sum < ssize(most) && sum <= limit; sum++) {
        if (most[sum] >= 0) {
            best = max(best, sum + min(most[sum], (limit - sum) / block) * block);
        }
    }

    cout << best << '\n';
}
