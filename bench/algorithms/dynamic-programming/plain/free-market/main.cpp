#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, justice;
    cin >> size >> justice;
    set<int64_t> sums = {0};

    for (int64_t price : readInts(size)) {
        for (int64_t sum : vector<int64_t>(sums.begin(), sums.end())) {
            sums.insert(sum + price);
        }
    }

    int64_t price = 0;
    int64_t days = 0;

    while (true) {
        // The most expensive set that can be had for the one of today.
        int64_t best = *prev(sums.upper_bound(price + justice));

        if (best == price) {
            break;
        }

        price = best;
        days++;
    }

    cout << price << ' ' << days << '\n';
}
