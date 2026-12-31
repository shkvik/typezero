#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 12345;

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

int main() {
    int64_t crimes, conditions;
    cin >> crimes >> conditions;
    map<char, vector<int64_t>> kinds;

    for (int64_t index = 0; index < conditions; index++) {
        char kind;
        int64_t times;
        cin >> kind >> times;
        kinds[kind].push_back(times);
    }

    // A state is the number of crimes of each kind modulo the product of its conditions.
    vector<int64_t> cycles;
    int64_t size = 1;

    for (const auto& [kind, list] : kinds) {
        cycles.push_back(accumulate(list.begin(), list.end(), int64_t(1), multiplies()));
        size *= cycles.back();
    }

    Matrix square(size, vector<int64_t>(size));

    for (int64_t state = 0; state < size; state++) {
        int64_t unit = 1;

        for (int64_t cycle : cycles) {
            int64_t own = state / unit % cycle;
            square[state][own == cycle - 1 ? state - own * unit : state + unit]++;
            unit *= cycle;
        }
    }

    Matrix row(1, vector<int64_t>(size));
    row[0][0] = 1;

    for (int64_t rest = crimes; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            row = product(row, square);
        }
        if (rest > 1) {
            square = product(square, square);
        }
    }

    int64_t total = 0;

    for (int64_t state = 0; state < size; state++) {
        int64_t rest = state;
        bool isFree = true;

        for (const auto& [kind, list] : kinds) {
            int64_t cycle = accumulate(list.begin(), list.end(), int64_t(1), multiplies());
            int64_t own = rest % cycle;
            rest /= cycle;
            isFree = isFree && ranges::any_of(list, [&](int64_t times) { return own % times == 0; });
        }

        total += isFree ? row[0][state] : 0;
    }

    cout << total % modulo << '\n';
}
