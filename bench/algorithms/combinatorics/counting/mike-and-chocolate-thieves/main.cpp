#include "../../../shared/shared.hpp"

using namespace std;

int64_t waysFor(int64_t most) {
    int64_t ways = 0;

    for (int64_t factor = 2; factor * factor * factor <= most; factor++) {
        ways += most / (factor * factor * factor);
    }

    return ways;
}

int main() {
    int64_t wanted;
    cin >> wanted;
    int64_t low = 0;
    int64_t high = 10'000'000'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (waysFor(middle) >= wanted ? high : low) = middle;
    }

    cout << (waysFor(high) == wanted ? high : -1) << '\n';
}
