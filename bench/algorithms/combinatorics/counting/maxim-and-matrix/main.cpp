#include "../../../shared/shared.hpp"

using namespace std;

int64_t choose(int64_t all, int64_t taken) {
    if (taken < 0 || taken > all) {
        return 0;
    }

    int64_t ways = 1;

    for (int64_t index = 1; index <= taken; index++) {
        ways = ways * (all - index + 1) / index;
    }

    return ways;
}

// The numbers up to the limit whose successors have so many ones.
int64_t numbersWith(int64_t limit, int64_t ones) {
    int64_t last = limit + 2;
    int64_t found = 0;

    for (int64_t bit = 42; bit >= 0; bit--) {
        if ((last >> bit & 1) == 1) {
            found += choose(bit, ones);
            ones--;
        }
    }

    return found;
}

int main() {
    int64_t limit;
    uint64_t sum;
    cin >> limit >> sum;
    int64_t found = has_single_bit(sum) ? numbersWith(limit, countr_zero(sum) + 1) : 0;
    cout << (sum == 1 ? found - 1 : found) << '\n';
}
