#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, rest;
    cin >> size >> rest;
    vector<vector<int64_t>> matrix(size, vector<int64_t>(size));

    for (int64_t row = 0; row < size; row++) {
        for (int64_t column = row; column < size; column++) {
            int64_t price = row == column ? 1 : 2;

            if (rest >= price) {
                matrix[row][column] = 1;
                matrix[column][row] = 1;
                rest -= price;
            }
        }
    }
    if (rest > 0) {
        cout << "-1\n";

        return 0;
    }

    for (const vector<int64_t>& line : matrix) {
        for (int64_t cell : line) {
            cout << cell << ' ';
        }

        cout << '\n';
    }
}
