#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t end, tank, station, journeys;
    cin >> end >> tank >> station >> journeys;
    int64_t left = tank - station;
    int64_t count = 0;
    bool isPossible = left >= 0;

    for (int64_t journey = 1; journey <= journeys; journey++) {
        int64_t ahead = journey % 2 == 1 ? end - station : station;
        int64_t needed = journey == journeys ? ahead : 2 * ahead;

        if (left < needed) {
            left = tank;
            count++;
        }

        isPossible &= left >= needed;
        left -= needed;
    }

    cout << (isPossible ? count : -1) << '\n';
}
