#include "../../../shared/shared.hpp"

using namespace std;

// How many numbers have the value on their paths.
int64_t pathsWith(int64_t size, int64_t value) {
    int64_t low = value;
    int64_t high = value | 1;
    int64_t paths = 0;

    while (low <= size) {
        paths += min(size, high) - low + 1;
        low *= 2;
        high = 2 * high + 1;
    }

    return paths;
}

int64_t largest(int64_t size, int64_t wanted, int64_t parity) {
    int64_t low = 0;
    int64_t high = size / 2 + 1;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (pathsWith(size, 2 * middle + parity) >= wanted ? low : high) = middle;
    }

    return 2 * low + parity;
}

int main() {
    int64_t size, wanted;
    cin >> size >> wanted;
    cout << max(largest(size, wanted, 0), largest(size, wanted, 1)) << '\n';
}
