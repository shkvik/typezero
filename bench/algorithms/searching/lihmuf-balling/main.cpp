#include "../../shared/shared.hpp"

using namespace std;

int64_t balls(int64_t step, int64_t boxes) {
    int64_t divisor = gcd(step, boxes);
    int64_t sum = divisor > 1 ? boxes : 0;

    for (int64_t round = 0; round < step / divisor; round++) {
        int64_t from = round * boxes / (step - 1) + 1;
        int64_t to = ((round + 1) * boxes - 1) / step;

        if (from <= to) {
            int64_t count = to - from + 1;
            sum += (from + to) * count / 2 * step - round * boxes * count;
        }
    }

    return sum;
}

int main() {
    int64_t boxes, most;
    cin >> boxes >> most;
    int64_t best = 1;
    int64_t largest = 0;

    for (int64_t step = 2; step <= most; step++) {
        int64_t own = balls(step, boxes);

        if (own > largest) {
            largest = own;
            best = step;
        }
    }

    cout << best << '\n';
}
