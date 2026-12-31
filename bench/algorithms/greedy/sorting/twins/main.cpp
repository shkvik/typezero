#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> coins = readInts(size);
    sort(coins.rbegin(), coins.rend());
    int64_t all = sumOf(coins);
    int64_t own = 0;
    int64_t taken = 0;

    while (2 * own <= all) {
        own += coins[taken];
        taken++;
    }

    cout << taken << '\n';
}
