#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Matrix = vector<vector<int64_t>>;

Matrix unitMatrix(size_t size) {
    Matrix result(size, vector<int64_t>(size));

    for (size_t row = 0; row < size; row++) {
        result[row][row] = 1;
    }

    return result;
}

vector<int64_t> applied(const vector<int64_t>& values, const Matrix& matrix) {
    vector<int64_t> result(values.size());

    for (size_t row = 0; row < values.size(); row++) {
        for (size_t column = 0; column < values.size(); column++) {
            result[column] = (result[column] + values[row] * matrix[row][column]) % modulo;
        }
    }

    return result;
}

Matrix operator*(const Matrix& first, const Matrix& second) {
    Matrix result;

    for (const vector<int64_t>& row : first) {
        result.push_back(applied(row, second));
    }

    return result;
}

// The blocks that are longer by the base: each one goes over all the shifts of the shorter ones.
vector<Matrix> longerBlocks(const vector<Matrix>& level) {
    size_t base = level.size();
    vector<Matrix> prefixes = {unitMatrix(base + 1)};
    vector<Matrix> suffixes = prefixes;

    for (size_t index = 0; index < base; index++) {
        prefixes.push_back(prefixes[index] * level[index]);
        suffixes.push_back(level[base - 1 - index] * suffixes[index]);
    }

    vector<Matrix> result;

    for (size_t shift = 0; shift < base; shift++) {
        result.push_back(suffixes[base - shift] * prefixes[shift]);
    }

    return result;
}

int main() {
    int64_t length, base;
    cin >> length >> base;
    vector<vector<Matrix>> levels(1);

    for (int64_t letter = 0; letter < base; letter++) {
        Matrix step = unitMatrix(base + 1);

        for (vector<int64_t>& row : step) {
            row[letter] = 1;
        }

        levels[0].push_back(step);
    }

    vector<int64_t> digits;

    for (int64_t rest = length; rest > 0;) {
        digits.push_back(rest % base);
        rest /= base;

        if (rest > 0) {
            levels.push_back(longerBlocks(levels.back()));
        }
    }

    vector<int64_t> values(base + 1);
    values[base] = 1;
    int64_t shift = 0;

    for (size_t level = digits.size(); level > 0; level--) {
        for (int64_t digit = 0; digit < digits[level - 1]; digit++) {
            values = applied(values, levels[level - 1][(shift + digit) % base]);
        }

        shift += digits[level - 1];
    }

    cout << sumOf(values) % modulo << '\n';
}
