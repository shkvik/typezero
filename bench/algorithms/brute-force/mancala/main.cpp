#include "../../shared/shared.hpp"

using namespace std;

int64_t scoreFrom(vector<int64_t> holes, int64_t start) {
    int64_t stones = exchange(holes[start], 0);

    if (stones == 0) {
        return 0;
    }

    int64_t score = 0;

    for (int64_t hole = 0; hole < 14; hole++) {
        int64_t extra = (hole - start + 13) % 14 < stones % 14 ? 1 : 0;
        int64_t count = holes[hole] + stones / 14 + extra;
        score += count % 2 == 0 ? count : 0;
    }

    return score;
}

int main() {
    vector<int64_t> holes = readInts(14);
    int64_t best = 0;

    for (int64_t start = 0; start < 14; start++) {
        best = max(best, scoreFrom(holes, start));
    }

    cout << best << '\n';
}
