#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    vector<vector<int64_t>> shapes(rows + 1, vector<int64_t>(columns + 1));

    for (int64_t height = 1; height <= rows; height++) {
        int64_t sum = 0;
        int64_t twice = 0;

        for (int64_t width = 2; width <= columns; width++) {
            sum = (sum + shapes[height - 1][width]) % modulo;
            twice = (twice + sum) % modulo;
            shapes[height][width] = (twice + 1) % modulo;
        }
    }

    int64_t total = 0;

    for (int64_t row = 1; row <= rows; row++) {
        for (int64_t width = 2; width <= columns; width++) {
            int64_t below = shapes[rows - row + 1][width] - shapes[rows - row][width] + modulo;
            int64_t own = shapes[row][width] * (below % modulo) % modulo;
            total = (total + own * (columns - width + 1)) % modulo;
        }
    }

    cout << total << '\n';
}
