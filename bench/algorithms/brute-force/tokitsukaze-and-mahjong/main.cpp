#include "../../shared/shared.hpp"

using namespace std;

int main() {
    map<string, int64_t> counts;

    for (const string& tile : readList<string>(3)) {
        counts[tile]++;
    }

    int64_t best = 3;

    for (char suit : string("mps")) {
        for (char rank = '1'; rank <= '9'; rank++) {
            best = min(best, 3 - counts[{rank, suit}]);
            int64_t missing = 0;

            for (char other = rank; other < rank + 3; other++) {
                missing += counts[{other, suit}] == 0 ? 1 : 0;
            }

            best = min(best, missing);
        }
    }

    cout << best << '\n';
}
