#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t digits, base, modulo;
    cin >> digits >> base >> modulo;
    int64_t share = power(base, modulo - 2, modulo);
    int64_t sign = digits % 2 == 0 ? 1 : -1;
    int64_t all = power(base, digits, modulo);
    int64_t turn = ((2 - digits % base) % base + base) % base;
    // The sums that are divisible get all the ones but one, the others lose one.
    auto extra = [&](int64_t half, int64_t size) {
        return turn * half % size == 0 ? size - 1 : -1;
    };

    int64_t total = 0;

    if (base % 2 == 1) {
        int64_t whole = power(base - 1, digits, modulo);

        for (int64_t half = 0; half < base; half++) {
            total += whole + sign * extra(half, base);
        }
    } else {
        int64_t whole = power(base - 2, digits, modulo);
        int64_t twos = sign * power(2, digits, modulo);

        for (int64_t half = 0; half < base / 2; half++) {
            total = (total + whole + twos * extra(half, base / 2) + all) % modulo;
        }
    }

    int64_t missed = (total % modulo + modulo) % modulo * share % modulo;
    cout << (all - missed + modulo) % modulo << '\n';
}
