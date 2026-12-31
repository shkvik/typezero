#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    array<int64_t, 6> counts = {};

    for (int64_t mark : readInts(size)) {
        counts[mark]++;
    }

    for (int64_t mark : readInts(size)) {
        counts[mark]--;
    }

    int64_t moves = 0;

    for (int64_t difference : counts) {
        if (difference % 2 != 0) {
            cout << "-1\n";

            return 0;
        }

        moves += abs(difference) / 2;
    }

    cout << moves / 2 << '\n';
}
