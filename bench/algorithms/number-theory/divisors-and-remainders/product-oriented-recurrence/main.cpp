#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Matrix = array<array<int64_t, 3>, 3>;

// The powers of the numbers are taken modulo one less than the prime.
Matrix product(const Matrix& one, const Matrix& other) {
    Matrix result = {};

    for (int row = 0; row < 3; row++) {
        for (int column = 0; column < 3; column++) {
            for (int middle = 0; middle < 3; middle++) {
                result[row][column] += one[row][middle] * other[middle][column] % (modulo - 1);
            }

            result[row][column] %= modulo - 1;
        }
    }

    return result;
}

int main() {
    int64_t index;
    cin >> index;
    vector<int64_t> starts = readInts(3);
    int64_t base;
    cin >> base;
    Matrix square = {{{1, 1, 1}, {1, 0, 0}, {0, 1, 0}}};
    Matrix result = {{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}};

    for (int64_t left = index - 3; left > 0; left /= 2) {
        if (left % 2 == 1) {
            result = product(result, square);
        }

        square = product(square, square);
    }

    int64_t answer = power(power(base, index % (modulo - 1), modulo), modulo - 2, modulo);

    for (int place = 0; place < 3; place++) {
        int64_t start = starts[2 - place] % modulo * power(base, 3 - place, modulo) % modulo;
        answer = answer * power(start, result[0][place], modulo) % modulo;
    }

    cout << answer << '\n';
}
