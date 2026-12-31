#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Row = vector<int64_t>;

int64_t inverseOf(int64_t value) {
    return power(value % modulo, modulo - 2, modulo);
}

// Solves the equations: the first column has the free terms, each other one has an unknown.
Row solve(vector<Row> rows) {
    for (size_t index = 0; index < rows.size(); index++) {
        size_t column = index + 1;
        size_t pivot = index;

        while (rows[pivot][column] == 0) {
            pivot++;
        }

        swap(rows[index], rows[pivot]);
        int64_t share = inverseOf(rows[index][column]);

        for (int64_t& value : rows[index]) {
            value = value * share % modulo;
        }

        for (size_t other = 0; other < rows.size(); other++) {
            int64_t factor = modulo - rows[other][column];

            for (size_t place = 0; other != index && place < rows[other].size(); place++) {
                rows[other][place] = (rows[other][place] + factor * rows[index][place]) % modulo;
            }
        }
    }

    Row values = {1};

    for (const Row& row : rows) {
        values.push_back((modulo - row[0]) % modulo);
    }

    return values;
}

int64_t expectedLength(int64_t length, int64_t place, int64_t most) {
    if (place == 1 || place == length) {
        return length;
    }

    int64_t width = most - 1;
    auto known = [&](int64_t value) {
        Row row(width);
        row[0] = value;

        return row;
    };

    Row shares;

    for (int64_t index = 0; index <= most + 1; index++) {
        shares.push_back(inverseOf(index));
    }

    // The expected length by the universes to the left and to the right, as a sum of the unknown ones.
    vector<vector<Row>> cells(most + 1, vector<Row>(most + 1));
    vector<Row> above;
    vector<Row> rows;

    for (int64_t first = 0; first < most; first++) {
        above.push_back(known(first + 1));

        if (first > 0 && first < width) {
            cells[first][1] = Row(width);
            cells[first][1][first] = 1;
        }
    }

    for (int64_t after = 1; after < width; after++) {
        Row before = known(after + 1);

        for (int64_t first = 1; first + after < most; first++) {
            int64_t whole = first + after + 1;
            int64_t broken = whole * shares[whole - 1] % modulo;
            Row later(width);

            for (int64_t index = 0; index < width; index++) {
                int64_t own = cells[first][after][index];
                int64_t cuts = (before[index] + above[first][index]) % modulo;
                later[index] = (most * own + (modulo - broken) * cuts) % modulo;
                before[index] = (before[index] + own) % modulo;
                above[first][index] = (above[first][index] + own) % modulo;
            }
            if (whole == most) {
                rows.push_back(later);
                continue;
            }

            int64_t born = (most - whole) * shares[whole + 1] % modulo;
            int64_t factor = modulo - born * (first + 1) % modulo;
            int64_t share = inverseOf(born * (after + 1));

            for (int64_t index = 0; index < width; index++) {
                later[index] =
                    (later[index] + factor * cells[first + 1][after][index]) % modulo * share % modulo;
            }

            cells[first][after + 1] = later;
        }
    }

    Row values = solve(rows);
    const Row& goal = cells[place - 1][length - place];
    int64_t sum = 0;

    for (size_t index = 0; index < goal.size(); index++) {
        sum = (sum + goal[index] * values[index]) % modulo;
    }

    return sum;
}

int main() {
    int64_t length, place, most;
    cin >> length >> place >> most;
    cout << expectedLength(length, place, most) << '\n';
}
