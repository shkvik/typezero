#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t logs, length, least;
    cin >> logs >> length >> least;
    bool canGnaw = false;

    for (int64_t factor = 1; factor * factor <= length; factor++) {
        if (length % factor == 0) {
            canGnaw =
                canGnaw || (factor >= least && factor < length) || (length / factor >= least && factor > 1);
        }
    }

    cout << (logs % 2 == 1 && canGnaw ? "Timur" : "Marsel") << '\n';
}
