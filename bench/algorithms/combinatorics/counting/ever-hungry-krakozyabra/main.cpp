#include "../../../shared/shared.hpp"

using namespace std;

// Looks through the sets of digits that can be left after the noughts.
struct Tails {
    string lower;
    string upper;
    array<int64_t, 10> digits = {};

    int64_t countFrom(int digit, int64_t rest) {
        if (digit > 9) {
            digits[0] = rest;

            return rest < int64_t(upper.size()) && fits(0, true, true) ? 1 : 0;
        }

        int64_t found = 0;

        for (int64_t taken = 0; taken <= rest; taken++) {
            digits[digit] = taken;
            found += countFrom(digit + 1, rest - taken);
        }

        return found;
    }

    bool fits(size_t place, bool isLow, bool isHigh) {
        if ((!isLow && !isHigh) || place == upper.size()) {
            return true;
        }

        int from = isLow ? lower[place] - '0' : 0;
        int to = isHigh ? upper[place] - '0' : 9;

        for (int digit = from; digit <= to; digit++) {
            if (digits[digit] == 0) {
                continue;
            }

            digits[digit]--;
            bool isFound = fits(place + 1, isLow && digit == from, isHigh && digit == to);
            digits[digit]++;

            if (isFound) {
                return true;
            }
        }

        return false;
    }
};

int main() {
    Tails tails;
    cin >> tails.lower >> tails.upper;
    tails.lower.insert(0, tails.upper.size() - tails.lower.size(), '0');
    cout << tails.countFrom(1, tails.upper.size()) << '\n';
}
