#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Matrix = vector<vector<int64_t>>;

Matrix product(const Matrix& one, const Matrix& other) {
    size_t size = one.size();
    Matrix result(size, vector<int64_t>(size));

    for (size_t row = 0; row < size; row++) {
        for (size_t middle = 0; middle < size; middle++) {
            for (size_t column = 0; column < size; column++) {
                result[row][column] =
                    (result[row][column] + one[row][middle] * other[middle][column]) % modulo;
            }
        }
    }

    return result;
}

int main() {
    int64_t size, steps;
    cin >> size >> steps;
    vector<int64_t> numbers = readInts(size);
    int64_t ones = sumOf(numbers);
    int64_t noughts = size - ones;
    int64_t most = min(noughts, ones);
    int64_t all = size * (size - 1) / 2;
    int64_t share = power(all, modulo - 2, modulo);
    // The chances to go from one number of wrong ones to another.
    Matrix square(most + 1, vector<int64_t>(most + 1));
    Matrix result = square;

    for (int64_t wrong = 0; wrong <= most; wrong++) {
        int64_t worse = (noughts - wrong) * (ones - wrong);
        int64_t better = wrong * wrong;
        result[wrong][wrong] = 1;
        square[wrong][wrong] = (all - worse - better) * share % modulo;

        if (wrong < most) {
            square[wrong][wrong + 1] = worse * share % modulo;
        }
        if (wrong > 0) {
            square[wrong][wrong - 1] = better * share % modulo;
        }
    }

    for (int64_t left = steps; left > 0; left /= 2) {
        if (left % 2 == 1) {
            result = product(result, square);
        }

        square = product(square, square);
    }

    int64_t start = accumulate(numbers.begin(), numbers.begin() + noughts, int64_t(0));
    cout << result[start][0] << '\n';
}
