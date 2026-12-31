#include "../../shared/shared.hpp"

using namespace std;

int64_t side(int64_t count, int64_t most) {
    if (most > count) {
        return count * (2 * most - count - 1) / 2;
    }

    return most * (most - 1) / 2 + count - most + 1;
}

int main() {
    int64_t hobbits, pillows, bed;
    cin >> hobbits >> pillows >> bed;
    int64_t low = 1;
    int64_t high = pillows + 1;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        int64_t needed = middle + side(bed - 1, middle) + side(hobbits - bed, middle);
        (needed <= pillows ? low : high) = middle;
    }

    cout << low << '\n';
}
