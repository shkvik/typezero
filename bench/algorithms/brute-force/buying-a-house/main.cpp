#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t houses, girl, money;
    cin >> houses >> girl >> money;
    int64_t best = INT64_MAX;

    for (int64_t house = 1; house <= houses; house++) {
        int64_t price;
        cin >> price;

        if (price > 0 && price <= money) {
            best = min(best, abs(house - girl) * 10);
        }
    }

    cout << best << '\n';
}
