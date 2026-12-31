#include "../../../shared/shared.hpp"

using namespace std;

// The largest divisor of the sum that leaves at least so many parts, 0 if there is none.
int64_t largest(int64_t sum, int64_t least) {
    int64_t best = 0;

    for (int64_t factor = 1; factor * factor <= sum; factor++) {
        if (sum % factor != 0) {
            continue;
        }

        int64_t other = sum / factor;

        if (other >= least) {
            best = max(best, factor);
        }
        if (factor >= least) {
            best = max(best, other);
        }
    }

    return best;
}

int main() {
    int64_t sum, size;
    cin >> sum >> size;
    int64_t divisor = largest(sum, size < 200'000 ? size * (size + 1) / 2 : sum + 1);

    if (divisor == 0) {
        cout << "-1\n";

        return 0;
    }

    for (int64_t index = 1; index < size; index++) {
        cout << index * divisor << ' ';
    }

    cout << sum - divisor * size * (size - 1) / 2 << '\n';
}
