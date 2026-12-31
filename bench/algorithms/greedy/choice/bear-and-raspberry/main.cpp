#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t days, rent;
    cin >> days >> rent;
    vector<int64_t> prices = readInts(days);
    int64_t best = 0;

    for (int64_t day = 1; day < days; day++) {
        best = max(best, prices[day - 1] - prices[day] - rent);
    }

    cout << best << '\n';
}
