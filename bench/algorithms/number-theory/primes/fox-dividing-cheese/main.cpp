#include "../../../shared/shared.hpp"

using namespace std;

// The counts of 2, 3 and 5, then what is left.
array<int64_t, 4> split(int64_t weight) {
    array<int64_t, 4> counts = {0, 0, 0, weight};
    array<int64_t, 3> factors = {2, 3, 5};

    for (int index = 0; index < 3; index++) {
        while (counts[3] % factors[index] == 0) {
            counts[3] /= factors[index];
            counts[index]++;
        }
    }

    return counts;
}

int main() {
    int64_t first, second;
    cin >> first >> second;
    array<int64_t, 4> one = split(first);
    array<int64_t, 4> other = split(second);
    int64_t steps = abs(one[0] - other[0]) + abs(one[1] - other[1]) + abs(one[2] - other[2]);
    cout << (one[3] == other[3] ? steps : -1) << '\n';
}
