#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, left;
    cin >> size >> left;
    vector<int64_t> costs = readInts(size);

    for (int64_t index = 1; index < size; index++) {
        costs[index] = min(costs[index], 2 * costs[index - 1]);
    }

    int64_t spent = 0;
    int64_t best = INT64_MAX;

    for (int64_t index = size - 1; index >= 0; index--) {
        int64_t volume = 1LL << index;
        spent += left / volume * costs[index];
        left %= volume;
        best = min(best, left > 0 ? spent + costs[index] : spent);
    }

    cout << best << '\n';
}
