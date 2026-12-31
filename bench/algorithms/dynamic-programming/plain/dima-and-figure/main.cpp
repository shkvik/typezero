#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Table = vector<vector<int64_t>>;

// The sums of a table, so any rectangle of it is taken at once.
struct Sums {
    Table cells;

    explicit Sums(const Table& values) : cells(values.size(), vector<int64_t>(values.size())) {
        for (size_t first = 1; first < values.size(); first++) {
            int64_t line = 0;

            for (size_t second = 1; second < values.size(); second++) {
                line += values[first][second];
                cells[first][second] = (cells[first - 1][second] + line) % modulo;
            }
        }
    }

    int64_t of(int64_t left1, int64_t left2, int64_t right1, int64_t right2) const {
        if (left1 > left2 || right1 > right2) {
            return 0;
        }

        const vector<int64_t>& low = cells[left1 - 1];
        const vector<int64_t>& high = cells[left2];

        return high[right2] - high[right1 - 1] - low[right2] + low[right1 - 1];
    }
};

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    // The figures that end with a segment: both sides may still go apart, only one of them, or none.
    array<Table, 4> tables;
    ranges::fill(tables, Table(columns + 2, vector<int64_t>(columns + 2)));
    int64_t total = 0;

    for (int64_t row = 0; row < rows; row++) {
        Sums both(tables[0]);
        Sums one(tables[1]);
        Sums other(tables[2]);
        Sums none(tables[3]);

        for (int64_t l = 1; l <= columns; l++) {
            for (int64_t r = l; r <= columns; r++) {
                array<int64_t, 4> own = {
                    1 + both.of(l, r, l, r),
                    one.of(1, l, l, r) + both.of(1, l - 1, l, r),
                    other.of(l, r, r, columns) + both.of(l, r, r + 1, columns),
                    none.of(1, l, r, columns) + other.of(1, l - 1, r, columns) +
                        one.of(1, l, r + 1, columns) + both.of(1, l - 1, r + 1, columns),
                };

                for (int index = 0; index < 4; index++) {
                    tables[index][l][r] = (own[index] % modulo + modulo) % modulo;
                    total += tables[index][l][r];
                }
            }
        }

        total %= modulo;
    }

    cout << total << '\n';
}
