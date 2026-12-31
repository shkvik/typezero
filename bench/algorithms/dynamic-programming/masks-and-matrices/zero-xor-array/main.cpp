#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The ways to take a number below each bound so that they have the given xor.
int64_t countBelow(const vector<int64_t>& bounds, int64_t parity) {
    int64_t above = accumulate(bounds.begin(), bounds.end(), parity, bit_xor());
    int64_t total = 0;

    for (int bit = 60; bit >= 0 && above >> (bit + 1) == 0; bit--) {
        int64_t whole = int64_t(1) << bit;
        // The parity of this bit, while all the numbers still go along their bounds, and after one of them is
        // free.
        array<int64_t, 2> tight = {1, 0};
        array<int64_t, 2> unbound = {0, 0};

        for (int64_t bound : bounds) {
            int64_t rest = (bound & (whole - 1)) % modulo;
            auto [tightEven, tightOdd] = tight;
            auto [even, odd] = unbound;

            if ((bound >> bit & 1) == 1) {
                int64_t loose = whole % modulo;
                unbound = {(odd * rest + even * loose + tightEven) % modulo,
                           (even * rest + odd * loose + tightOdd) % modulo};
                tight = {tightOdd * rest % modulo, tightEven * rest % modulo};
            } else {
                unbound = {even * rest % modulo, odd * rest % modulo};
                tight = {tightEven * rest % modulo, tightOdd * rest % modulo};
            }
        }

        total += unbound[parity >> bit & 1];
    }

    return total % modulo;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> values = readInts(size);
    int64_t parity = accumulate(values.begin(), values.end(), int64_t(0), bit_xor());
    int64_t total = 0;

    for (int64_t mask = 0; mask < 1 << (size - 1); mask++) {
        vector<int64_t> bounds;

        for (int64_t gap = 0; gap < size - 1; gap++) {
            bounds.push_back((mask >> gap & 1) == 1 ? values[gap] : values[gap + 1] + 1);
        }

        int64_t ways = countBelow(bounds, parity);
        total += popcount(uint64_t(mask)) % 2 == 0 ? ways : modulo - ways;
    }

    cout << total % modulo << '\n';
}
