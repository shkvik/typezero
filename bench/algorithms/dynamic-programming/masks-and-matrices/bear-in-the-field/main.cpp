#include "../../../shared/shared.hpp"

using namespace std;

using Matrix = array<array<int64_t, 6>, 6>;

// What a second does with the place, the speed, the time and the unit.
constexpr Matrix step = {{
    {2, 1, 1, 0, 1, 2},
    {1, 2, 0, 1, 1, 2},
    {1, 1, 1, 0, 1, 2},
    {1, 1, 0, 1, 1, 2},
    {0, 0, 0, 0, 1, 1},
    {0, 0, 0, 0, 0, 1},
}};

Matrix product(const Matrix& one, const Matrix& other, int64_t size) {
    Matrix result = {};

    for (int row = 0; row < 6; row++) {
        for (int column = 0; column < 6; column++) {
            for (int middle = 0; middle < 6; middle++) {
                result[row][column] = (result[row][column] + one[row][middle] * other[middle][column]) % size;
            }
        }
    }

    return result;
}

int main() {
    int64_t size, x, y, dx, dy, seconds;
    cin >> size >> x >> y >> dx >> dy >> seconds;
    Matrix square = step;
    Matrix result = {};

    for (int index = 0; index < 6; index++) {
        result[index][index] = 1;
    }

    for (int64_t rest = seconds; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            result = product(result, square, size);
        }

        square = product(square, square, size);
    }

    array<int64_t, 6> start = {x - 1, y - 1, dx, dy, 0, 1};

    for (int row = 0; row < 2; row++) {
        int64_t sum = 0;

        for (int index = 0; index < 6; index++) {
            sum = (sum + (start[index] % size + size) % size * result[row][index]) % size;
        }

        cout << sum + 1 << ' ';
    }
}
