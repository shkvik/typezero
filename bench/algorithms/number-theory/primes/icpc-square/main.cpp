#include "../../../shared/shared.hpp"

using namespace std;

int64_t smallestFactor(int64_t value) {
    for (int64_t factor = 2; factor * factor <= value; factor++) {
        if (value % factor == 0) {
            return factor;
        }
    }

    return value;
}

int64_t highest(int64_t floors, int64_t reach) {
    if (floors == 1 || reach == 0) {
        return 1;
    }

    int64_t top = min(floors, 2 * reach);

    return top % 2 == 0 || top - top / smallestFactor(top) <= reach ? top : top - 1;
}

int main() {
    int64_t floors, reach, start;
    cin >> floors >> reach >> start;
    cout << start * highest(floors / start, reach / start) << '\n';
}
