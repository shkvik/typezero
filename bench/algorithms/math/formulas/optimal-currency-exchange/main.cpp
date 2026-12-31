#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rubles, dollar, euro;
    cin >> rubles >> dollar >> euro;
    euro *= 5;
    int64_t best = rubles;

    for (int64_t bills = 0; bills * euro <= rubles; bills++) {
        best = min(best, (rubles - bills * euro) % dollar);
    }

    cout << best << '\n';
}
