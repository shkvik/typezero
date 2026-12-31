#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t size, bits;
        cin >> size >> bits;
        int64_t half = power(2, size - 1, modulo);

        if (size % 2 == 1) {
            cout << power(half + 1, bits, modulo) << '\n';
            continue;
        }

        int64_t same = (half + modulo - 1) % modulo;
        int64_t all = 2 * half % modulo;
        int64_t ways = 1;
        int64_t unbound = 1;

        for (int64_t bit = 0; bit < bits; bit++) {
            ways = (same * ways + unbound) % modulo;
            unbound = unbound * all % modulo;
        }

        cout << ways << '\n';
    }
}
