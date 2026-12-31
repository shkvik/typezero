#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    vector<string> grid = readList<string>(rows);
    auto isPig = [&](int64_t row, int64_t column) {
        return row >= 0 && row < rows && column >= 0 && column < columns && grid[row][column] == 'P';
    };

    int64_t eaten = 0;

    for (int64_t row = 0; row < rows; row++) {
        for (int64_t column = 0; column < columns; column++) {
            bool hasPig = isPig(row - 1, column) || isPig(row + 1, column) || isPig(row, column - 1) ||
                          isPig(row, column + 1);
            if (grid[row][column] == 'W' && hasPig) {
                eaten++;
            }
        }
    }

    cout << eaten << '\n';
}
