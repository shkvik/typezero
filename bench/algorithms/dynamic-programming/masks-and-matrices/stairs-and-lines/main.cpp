#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Matrix = vector<vector<int64_t>>;

Matrix product(const Matrix& one, const Matrix& other) {
    size_t size = other.size();
    Matrix result(one.size(), vector<int64_t>(size));

    for (size_t row = 0; row < one.size(); row++) {
        for (size_t middle = 0; middle < size; middle++) {
            int64_t value = one[row][middle];

            for (size_t column = 0; value != 0 && column < size; column++) {
                result[row][column] = (result[row][column] + value * other[middle][column]) % modulo;
            }
        }
    }

    return result;
}

// The ways to paint the lines across a column, if some of its squares have both sides painted.
int64_t waysAcross(int64_t both, int height) {
    int64_t unpainted = 0;
    int64_t painted = 1;

    for (int row = 0; row < height; row++) {
        int64_t all = unpainted + painted;
        painted = (both >> row & 1) == 1 ? unpainted : all;
        unpainted = row == height - 1 ? 0 : all;
    }

    return painted;
}

int main() {
    vector<int64_t> counts = {1};

    for (int height = 1; height <= 7; height++) {
        int64_t width;
        cin >> width;
        int64_t size = 1 << height;
        Matrix row(1, vector<int64_t>(size));

        for (size_t mask = 0; mask < counts.size(); mask++) {
            row[0][mask | size / 2] = counts[mask];
        }

        Matrix square(size, vector<int64_t>(size));

        for (int64_t one = 0; one < size; one++) {
            for (int64_t other = 0; other < size; other++) {
                square[one][other] = waysAcross(one & other, height);
            }
        }

        for (int64_t rest = width; rest > 0; rest /= 2) {
            if (rest % 2 == 1) {
                row = product(row, square);
            }
            if (rest > 1) {
                square = product(square, square);
            }
        }

        counts = row[0];
    }

    cout << counts.back() << '\n';
}
