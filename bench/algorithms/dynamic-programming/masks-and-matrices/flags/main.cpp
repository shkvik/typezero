#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr int states = 9;

using Matrix = array<array<int64_t, states>, states>;

Matrix product(const Matrix& one, const Matrix& other) {
    Matrix result = {};

    for (int row = 0; row < states; row++) {
        for (int column = 0; column < states; column++) {
            for (int middle = 0; middle < states; middle++) {
                result[row][column] =
                    (result[row][column] + one[row][middle] * other[middle][column]) % modulo;
            }
        }
    }

    return result;
}

// The last pair of stripes goes to the next one; the last state sums up all the lengths.
Matrix stepMatrix() {
    const array<string, 8> pairs = {"WB", "BW", "WR", "RW", "YB", "BY", "YR", "RY"};
    Matrix result = {};
    result[8][8] = 1;

    for (int from = 0; from < 8; from++) {
        result[from][8] = 1;

        for (int to = 0; to < 8; to++) {
            string line = pairs[from] + pairs[to][1];
            bool isJoined = pairs[from][1] == pairs[to][0];
            result[from][to] = isJoined && line != "BWR" && line != "RWB" ? 1 : 0;
        }
    }

    return result;
}

int64_t flagsUpTo(int64_t most) {
    if (most <= 1) {
        return most * 4;
    }

    Matrix square = stepMatrix();
    Matrix result = {};

    for (int index = 0; index < states; index++) {
        result[index][index] = 1;
    }

    for (int64_t rest = most - 1; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            result = product(result, square);
        }

        square = product(square, square);
    }

    int64_t total = 4;

    for (int from = 0; from < 8; from++) {
        total += result[from][8];
    }

    return total % modulo;
}

int64_t different(int64_t most) {
    return (flagsUpTo(most) + flagsUpTo((most + 1) / 2)) % modulo * ((modulo + 1) / 2) % modulo;
}

int main() {
    int64_t from, to;
    cin >> from >> to;
    cout << (different(to) - different(from - 1) + modulo) % modulo << '\n';
}
