#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int64_t inverse(int64_t value) {
    return power(value, modulo - 2, modulo);
}

int main() {
    int64_t radius;
    cin >> radius;
    vector<int64_t> chances = readInts(4);
    int64_t share = inverse(accumulate(chances.begin(), chances.end(), 0LL));

    for (int64_t& chance : chances) {
        chance = chance * share % modulo;
    }

    int64_t width = 2 * radius + 1;
    vector<int64_t> places(width * width, -1);
    vector<int64_t> cells;

    for (int64_t cell = 0; cell < width * width; cell++) {
        int64_t x = cell / width - radius;
        int64_t y = cell % width - radius;

        if (x * x + y * y <= radius * radius) {
            places[cell] = cells.size();
            cells.push_back(cell);
        }
    }

    int64_t size = cells.size();
    int64_t band = width + 1;
    vector<vector<int64_t>> rows(size, vector<int64_t>(2 * band + 1));
    vector<int64_t> free(size, 1);

    for (int64_t row = 0; row < size; row++) {
        int64_t cell = cells[row];
        int64_t x = cell / width;
        int64_t y = cell % width;
        array<int64_t, 4> goals = {
            x > 0 ? places[cell - width] : -1,
            y > 0 ? places[cell - 1] : -1,
            x + 1 < width ? places[cell + width] : -1,
            y + 1 < width ? places[cell + 1] : -1,
        };

        rows[row][band] = 1;

        for (size_t index = 0; index < goals.size(); index++) {
            if (goals[index] >= 0) {
                rows[row][band + goals[index] - row] = modulo - chances[index];
            }
        }
    }

    for (int64_t row = 0; row < size; row++) {
        const vector<int64_t>& own = rows[row];
        int64_t pivot = inverse(own[band]);

        for (int64_t below = row + 1; below <= row + band && below < size; below++) {
            vector<int64_t>& other = rows[below];
            int64_t shift = band + row - below;

            if (other[shift] == 0) {
                continue;
            }

            int64_t factor = modulo - other[shift] * pivot % modulo;

            for (int64_t step = 0; step <= band; step++) {
                if (own[band + step] != 0) {
                    other[shift + step] = (other[shift + step] + factor * own[band + step]) % modulo;
                }
            }

            free[below] = (free[below] + factor * free[row]) % modulo;
        }
    }

    vector<int64_t> values(size);

    for (int64_t row = size - 1; row >= 0; row--) {
        int64_t rest = free[row];

        for (int64_t step = 1; step <= band && row + step < size; step++) {
            rest = (rest + (modulo - rows[row][band + step]) * values[row + step]) % modulo;
        }

        values[row] = rest * inverse(rows[row][band]) % modulo;
    }

    cout << values[places[radius * width + radius]] << '\n';
}
