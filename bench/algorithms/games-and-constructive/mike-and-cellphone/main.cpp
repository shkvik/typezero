#include "../../shared/shared.hpp"

using namespace std;

bool isKey(int row, int column) {
    return (row >= 0 && row <= 2 && column >= 0 && column <= 2) || (row == 3 && column == 1);
}

int main() {
    int64_t size;
    string digits;
    cin >> size >> digits;
    int64_t numbers = 0;

    for (int up = -3; up <= 3; up++) {
        for (int across = -2; across <= 2; across++) {
            bool isInside = ranges::all_of(digits, [&](char digit) {
                int row = digit == '0' ? 3 : (digit - '1') / 3;
                int column = digit == '0' ? 1 : (digit - '1') % 3;

                return isKey(row + up, column + across);
            });

            numbers += isInside ? 1 : 0;
        }
    }

    cout << (numbers == 1 ? "YES" : "NO") << '\n';
}
