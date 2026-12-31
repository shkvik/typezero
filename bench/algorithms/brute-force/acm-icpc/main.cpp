#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> scores = readInts(6);
    int64_t total = accumulate(scores.begin(), scores.end(), 0LL);
    bool isPossible = false;

    for (int mask = 0; mask < 64; mask++) {
        int64_t players = 0;
        int64_t team = 0;

        for (int index = 0; index < 6; index++) {
            if ((mask >> index & 1) == 1) {
                players++;
                team += scores[index];
            }
        }

        isPossible |= players == 3 && 2 * team == total;
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
