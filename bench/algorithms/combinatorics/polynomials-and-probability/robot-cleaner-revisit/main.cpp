#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t share = power(100, modulo - 2, modulo);
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t rows, columns, row, column, dirtRow, dirtColumn, chance;
        cin >> rows >> columns >> row >> column >> dirtRow >> dirtColumn >> chance;
        int64_t missed = (100 - chance) * share % modulo;
        int64_t period = lcm(2 * (rows - 1), 2 * (columns - 1));
        int64_t stepRow = 1;
        int64_t stepColumn = 1;
        int64_t product = 1;
        int64_t sum = 0;

        for (int64_t second = 0; second < period; second++) {
            if (row == dirtRow || column == dirtColumn) {
                product = product * missed % modulo;
            }

            sum = (sum + product) % modulo;

            if (row + stepRow < 1 || row + stepRow > rows) {
                stepRow = -stepRow;
            }
            if (column + stepColumn < 1 || column + stepColumn > columns) {
                stepColumn = -stepColumn;
            }

            row += stepRow;
            column += stepColumn;
        }

        cout << sum * power((1 - product + modulo) % modulo, modulo - 2, modulo) % modulo << '\n';
    }
}
