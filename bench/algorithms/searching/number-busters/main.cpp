#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, w, x, c;
    cin >> a >> b >> w >> x >> c;
    int64_t low = -1;
    int64_t high = 10'000'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        int64_t taken = middle * x - b;
        int64_t steps = taken > 0 ? (taken - 1) / w + 1 : 0;
        (c - middle <= a - steps ? high : low) = middle;
    }

    cout << high << '\n';
}
