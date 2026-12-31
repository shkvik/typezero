#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t limit = 1'000'000'000'000'000'000;
constexpr array<int64_t, 15> primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47};

int64_t smallest(size_t index, int64_t value, int64_t wanted, int64_t most) {
    if (wanted == 1) {
        return value;
    }
    if (index == primes.size()) {
        return limit;
    }

    int64_t best = limit;

    for (int64_t count = 1; count <= most && value <= limit / primes[index]; count++) {
        value *= primes[index];

        if (wanted % (count + 1) == 0) {
            best = min(best, smallest(index + 1, value, wanted / (count + 1), count));
        }
    }

    return best;
}

int main() {
    int64_t wanted;
    cin >> wanted;
    cout << smallest(0, 1, wanted, 60) << '\n';
}
