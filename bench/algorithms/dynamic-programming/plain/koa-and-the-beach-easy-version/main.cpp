#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t length, tide, most;
        cin >> length >> tide >> most;
        int64_t period = 2 * tide;
        // The moments of the tide when one can stand in the place.
        vector<bool> isDry(period, true);

        for (int64_t depth : readInts(length)) {
            vector<bool> later(period);

            for (int64_t round = 0; round < 2 * period; round++) {
                int64_t moment = round % period;
                int64_t before = (moment + period - 1) % period;

                if (depth + min(moment, period - moment) <= most && (isDry[before] || later[before])) {
                    later[moment] = true;
                }
            }

            isDry = later;
        }

        cout << (ranges::contains(isDry, true) ? "Yes" : "No") << '\n';
    }
}
