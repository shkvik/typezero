#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The set of digits after one more; the noughts in front do not count.
int extended(int mask, int digit) {
    return mask == 0 && digit == 0 ? 0 : mask | 1 << digit;
}

int64_t totalUpTo(int64_t top, int64_t limit) {
    array<int64_t, 1024> counts = {};
    array<int64_t, 1024> sums = {};
    int border = 0;
    int64_t value = 0;

    for (char symbol : to_string(top)) {
        int own = symbol - '0';
        array<int64_t, 1024> laterCounts = {};
        array<int64_t, 1024> laterSums = {};

        for (int mask = 0; mask < 1024; mask++) {
            for (int digit = 0; digit < 10; digit++) {
                int goal = extended(mask, digit);
                laterCounts[goal] = (laterCounts[goal] + counts[mask]) % modulo;
                laterSums[goal] = (laterSums[goal] + sums[mask] * 10 + digit * counts[mask]) % modulo;
            }
        }

        for (int digit = 0; digit < own; digit++) {
            int goal = extended(border, digit);
            laterCounts[goal]++;
            laterSums[goal] = (laterSums[goal] + value * 10 + digit) % modulo;
        }

        border = extended(border, own);
        value = (value * 10 + own) % modulo;
        counts = laterCounts;
        sums = laterSums;
    }

    auto fits = [&](int mask) {
        return popcount(unsigned(mask)) <= limit;
    };

    int64_t result = fits(border) ? value : 0;

    for (int mask = 0; mask < 1024; mask++) {
        result += fits(mask) ? sums[mask] : 0;
    }

    return result % modulo;
}

int main() {
    int64_t low, high, limit;
    cin >> low >> high >> limit;
    cout << (totalUpTo(high, limit) - totalUpTo(low - 1, limit) + modulo) % modulo << '\n';
}
