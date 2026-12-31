#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// For each last digit the scales of the factor that give it.
array<int64_t, 10> marksOf(int64_t factor, int64_t scales) {
    array<int64_t, 10> result = {};

    for (int64_t scale = 1; scale <= scales; scale++) {
        result[factor * scale] |= 1 << (scale - 1);
    }

    return result;
}

// The pairs with one ratio, digit after digit from the last one.
int64_t fractions(const string& digits, int64_t x, int64_t y) {
    int64_t scales = 9 / y;
    int64_t masks = 1 << scales;
    array<int64_t, 10> marksX = marksOf(x, scales);
    array<int64_t, 10> marksY = marksOf(y, scales);
    vector<int64_t> ways(x * y * masks * masks * 2);
    ways[0] = 1;

    for (size_t index = digits.size(); index > 0; index--) {
        int64_t limit = digits[index - 1] - '0';
        vector<int64_t> later(ways.size());

        for (int64_t cell = 0; cell < ssize(ways); cell++) {
            if (ways[cell] == 0) {
                continue;
            }

            int64_t maskY = cell / 2 % masks;
            int64_t maskX = cell / 2 / masks % masks;
            int64_t carries = cell / 2 / masks / masks;

            for (int64_t digit = 0; digit < 10; digit++) {
                int64_t ownX = carries / y + digit * x;
                int64_t ownY = carries % y + digit * y;
                int64_t laterX = maskX | marksX[ownX % 10];
                int64_t laterY = maskY | marksY[ownY % 10];
                int64_t over = ownY % 10 == limit ? cell % 2 : (ownY % 10 > limit ? 1 : 0);
                int64_t& goal =
                    later[(((ownX / 10 * y + ownY / 10) * masks + laterX) * masks + laterY) * 2 + over];
                goal = (goal + ways[cell]) % modulo;
            }
        }

        ways = later;
    }

    int64_t total = 0;

    for (int64_t maskX = 0; maskX < masks; maskX++) {
        for (int64_t maskY = 0; maskY < masks; maskY++) {
            total += (maskX & maskY) != 0 ? ways[(maskX * masks + maskY) * 2] : 0;
        }
    }

    return total % modulo;
}

int main() {
    string digits;
    cin >> digits;
    int64_t total = 0;

    for (char digit : digits) {
        total = (total * 10 + digit - '0') % modulo;
    }

    for (int64_t y = 2; y <= 9; y++) {
        for (int64_t x = 1; x < y; x++) {
            if (gcd(x, y) == 1) {
                total = (total + 2 * fractions(digits, x, y)) % modulo;
            }
        }
    }

    cout << total << '\n';
}
