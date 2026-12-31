#include "../../shared/shared.hpp"

using namespace std;

// The smallest number from "low" + 1 on that fits; all the numbers after it fit too.
int64_t firstFrom(int64_t low, const function<bool(int64_t)>& fits) {
    int64_t high = 2'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (fits(middle) ? high : low) = middle;
    }

    return high;
}

int main() {
    int64_t packs, fence;
    cin >> packs >> fence;

    if (fence >= 2'000'000'000 || fence * (fence + 1) / 2 >= packs) {
        cout << firstFrom(0, [&](int64_t middle) { return middle * (middle + 1) / 2 >= packs; }) << '\n';

        return 0;
    }

    int64_t wall = fence * (fence - 1) / 2;
    int64_t low = firstFrom(fence, [&](int64_t middle) { return middle * middle - wall > packs; }) - 1;
    int64_t rest = packs - (low * low - wall);
    cout << 2 * low - fence + (rest + low - 1) / low << '\n';
}
