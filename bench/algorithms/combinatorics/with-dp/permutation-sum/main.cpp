#include "../../../shared/shared.hpp"

using namespace std;

// The ways to choose the second permutation when the first one is in order.
int64_t waysFrom(int64_t size, int64_t row, int64_t columns, int64_t sums) {
    if (row == size) {
        return 1;
    }

    int64_t total = 0;

    for (int64_t column = 0; column < size; column++) {
        int64_t own = 1 << column;
        int64_t place = 1 << (row + column) % size;

        if ((columns & own) == 0 && (sums & place) == 0) {
            total += waysFrom(size, row + 1, columns | own, sums | place);
        }
    }

    return total;
}

int main() {
    int64_t size;
    cin >> size;

    if (size % 2 == 0) {
        cout << "0\n";

        return 0;
    }

    int64_t result = waysFrom(size, 1, 1, 1) * size;

    for (int64_t factor = 1; factor <= size; factor++) {
        result = result * factor % 1'000'000'007;
    }

    cout << result << '\n';
}
