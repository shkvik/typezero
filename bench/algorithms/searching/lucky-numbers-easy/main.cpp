#include "../../shared/shared.hpp"

using namespace std;

int64_t smallest(int64_t value, int64_t fours, int64_t sevens, int64_t least) {
    int64_t best = fours == sevens && value >= least ? value : INT64_MAX;

    if (fours < 5) {
        best = min(best, smallest(value * 10 + 4, fours + 1, sevens, least));
    }
    if (sevens < 5) {
        best = min(best, smallest(value * 10 + 7, fours, sevens + 1, least));
    }

    return best;
}

int main() {
    int64_t least;
    cin >> least;
    cout << smallest(0, 0, 0, least) << '\n';
}
