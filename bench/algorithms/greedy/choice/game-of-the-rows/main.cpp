#include "../../../shared/shared.hpp"

using namespace std;

bool canSeat(int64_t rows, const vector<int64_t>& groups) {
    int64_t fours = rows;
    int64_t twos = 2 * rows;
    int64_t ones = 0;
    int64_t pairs = 0;
    int64_t singles = 0;

    for (int64_t left : groups) {
        while (left >= 3) {
            if (fours > 0) {
                fours--;
                left -= 4;
            } else if (twos > 0) {
                twos--;
                left -= 2;
            } else {
                return false;
            }
        }

        pairs += left == 2 ? 1 : 0;
        singles += left == 1 ? 1 : 0;
    }

    for (; pairs > 0; pairs--) {
        if (twos > 0) {
            twos--;
        } else if (fours > 0) {
            fours--;
            ones++;
        } else {
            singles += 2;
        }
    }

    return singles <= ones + twos + 2 * fours;
}

int main() {
    int64_t rows, size;
    cin >> rows >> size;
    cout << (canSeat(rows, readInts(size)) ? "YES" : "NO") << '\n';
}
