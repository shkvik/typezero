#include "../../shared/shared.hpp"

using namespace std;

// If the player to move loses with two piles: each row and each diagonal has one such place.
bool isLosing(int64_t first, int64_t second) {
    set<int64_t> columns;
    set<int64_t> diagonals;

    for (int64_t row = 0;; row++) {
        int64_t column = 0;

        while (columns.contains(column) || diagonals.contains(row - column)) {
            column++;
        }
        if (row == first) {
            return column == second;
        }

        columns.insert(column);
        diagonals.insert(row - column);
    }
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> piles = readInts(size);
    bool isFirst = size == 2 ? !isLosing(piles[0], piles[1])
                             : accumulate(piles.begin(), piles.end(), int64_t(0), bit_xor()) != 0;
    cout << (isFirst ? "BitLGM" : "BitAryo") << '\n';
}
