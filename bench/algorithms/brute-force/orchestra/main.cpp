#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rows, columns, size, least;
    cin >> rows >> columns >> size >> least;
    vector<pair<int64_t, int64_t>> violas(size);

    for (auto& [row, column] : violas) {
        cin >> row >> column;
    }

    int64_t pictures = 0;

    for (int64_t top = 1; top <= rows; top++) {
        for (int64_t bottom = top; bottom <= rows; bottom++) {
            for (int64_t left = 1; left <= columns; left++) {
                for (int64_t right = left; right <= columns; right++) {
                    int64_t inside = 0;

                    for (auto [row, column] : violas) {
                        if (row >= top && row <= bottom && column >= left && column <= right) {
                            inside++;
                        }
                    }

                    pictures += inside >= least ? 1 : 0;
                }
            }
        }
    }

    cout << pictures << '\n';
}
