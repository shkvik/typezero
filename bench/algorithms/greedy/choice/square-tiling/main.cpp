#include "../../../shared/shared.hpp"

using namespace std;

// The cells have a frame around, so that every cell has four neighbors.
class Tiling {
    vector<string> cells;

    char smallest(int64_t row, int64_t column, bool hasLeft) const {
        string near = {cells[row - 1][column], cells[row][column + 1],
                       hasLeft ? cells[row][column - 1] : '#'};
        char letter = 'A';

        while (near.contains(letter)) {
            letter++;
        }

        return letter;
    }

    void paintSquare(int64_t row, int64_t column) {
        char letter = smallest(row, column, true);
        int64_t size = 1;
        while (cells[row + size][column] == ' ' && cells[row][column + size] == ' ' &&
               smallest(row, column + size, false) == letter) {
            size++;
        }

        for (int64_t down = row; down < row + size; down++) {
            cells[down].replace(column, size, size, letter);
        }
    }

public:
    Tiling(int64_t rows, int64_t columns) : cells(rows + 2, '#' + string(columns, ' ') + '#') {
        cells.front() = string(columns + 2, '#');
        cells.back() = cells.front();

        for (int64_t row = 1; row <= rows; row++) {
            for (int64_t column = 1; column <= columns; column++) {
                if (cells[row][column] == ' ') {
                    paintSquare(row, column);
                }
            }

            cout << cells[row].substr(1, columns) << '\n';
        }
    }
};

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    Tiling tiling(rows, columns);
}
