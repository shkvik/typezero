#include "../../../shared/shared.hpp"

using namespace std;

constexpr int freeBead = -1;

// The ways to fill the free beads so that the row is above neither its turned nor its inverted form.
int64_t strings(const vector<int>& beads) {
    int size = static_cast<int>(beads.size());
    array<int64_t, 4> ways = {1, 1, 1, 1};

    for (int place = (size - 1) / 2; place >= 0; place--) {
        int other = size - 1 - place;
        array<int64_t, 4> later = {};

        for (int state = 0; state < 4; state++) {
            for (int pair = 0; pair < 4; pair++) {
                int left = pair / 2;
                int right = pair % 2;
                bool isLess = state / 2 == 1;
                bool isLessTurned = state % 2 == 1;
                bool isFree = (beads[place] == freeBead || beads[place] == left) &&
                              (beads[other] == freeBead || beads[other] == right);
                bool isRight = (isLess || left <= right) && (isLessTurned || left <= 1 - right);

                if (isFree && isRight && (place < other || left == right)) {
                    int less = isLess || left < right ? 2 : 0;
                    int turned = isLessTurned || left < 1 - right ? 1 : 0;
                    later[state] += ways[less + turned];
                }
            }
        }

        ways = later;
    }

    return ways[0];
}

int main() {
    int64_t size, index;
    cin >> size >> index;
    vector<int> beads(size, freeBead);
    int64_t rank = index + 1;
    beads[0] = 0;

    if (strings(beads) < rank) {
        cout << -1 << '\n';

        return 0;
    }

    for (int64_t place = 1; place < size; place++) {
        beads[place] = 0;
        int64_t own = strings(beads);

        if (own < rank) {
            rank -= own;
            beads[place] = 1;
        }
    }

    for (int bead : beads) {
        cout << bead;
    }

    cout << '\n';
}
