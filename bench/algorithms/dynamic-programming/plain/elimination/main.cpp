#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t mainRound, additional, winners, rounds, prechosen;
    cin >> mainRound >> additional >> winners >> rounds >> prechosen;
    int64_t needed = winners * rounds - prechosen;
    int64_t best = INT64_MAX;

    for (int64_t held = 0; held <= rounds; held++) {
        best = min(best, held * mainRound + max<int64_t>(0, needed - held * winners) * additional);
    }

    cout << best << '\n';
}
