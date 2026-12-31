#include "../../../shared/shared.hpp"

using namespace std;

struct Metro {
    int64_t stations;
    int64_t red;

    int64_t ride(int64_t station, int64_t length) const {
        int64_t step = length % stations;

        return station < red ? (station + step) % stations : (station - step + stations) % stations;
    }

    int64_t last(int64_t station, int64_t rides) const {
        for (; rides % stations != 0; rides--) {
            station = ride(station, rides);
        }

        // A block of rides starts at a station with a length that divides by the number of stations.
        vector<int64_t> seen(stations, -1);

        for (int64_t blocks = rides / stations; blocks > 0; blocks--) {
            if (seen[station] >= 0) {
                blocks %= seen[station] - blocks;

                if (blocks == 0) {
                    break;
                }

                seen.assign(stations, -1);
            }

            seen[station] = blocks;

            for (int64_t length = stations; length > 0; length--) {
                station = ride(station, length);
            }
        }

        return station;
    }
};

int main() {
    int64_t stations, red, start, rides;
    cin >> stations >> red >> start >> rides;
    cout << Metro{stations, red}.last(start - 1, rides) + 1 << '\n';
}
