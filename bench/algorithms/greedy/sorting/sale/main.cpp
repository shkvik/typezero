#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, most;
    cin >> size >> most;
    vector<int64_t> prices = readInts(size);
    sort(prices.begin(), prices.end());
    int64_t sum = 0;

    for (int64_t index = 0; index < most; index++) {
        sum -= min<int64_t>(0, prices[index]);
    }

    cout << sum << '\n';
}
