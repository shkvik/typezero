#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t bomb = -1'000'000'000;

struct Thing {
    int64_t row;
    int64_t column;
    int64_t kind;
};

// Which things have a ray to the right that a step down from this cell crosses.
int64_t crossed(const vector<Thing>& things, int64_t row, int64_t column) {
    int64_t mask = 0;

    for (size_t index = 0; index < things.size(); index++) {
        if (things[index].row == row && things[index].column < column) {
            mask |= 1 << index;
        }
    }

    return mask;
}

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    vector<string> field = readList<string>(rows);
    vector<Thing> things;
    vector<int64_t> prices = {bomb};
    int64_t start = 0;

    for (int64_t row = 0; row < rows; row++) {
        for (int64_t column = 0; column < columns; column++) {
            char letter = field[row][column];

            if (letter == 'B') {
                things.push_back({row, column, 0});
            } else if (letter >= '1' && letter <= '8') {
                things.push_back({row, column, letter - '0'});
            } else if (letter == 'S') {
                start = row * columns + column;
            }
        }
    }

    for (const Thing& thing : things) {
        if (thing.kind > 0) {
            int64_t price;
            cin >> price;
            prices.push_back(price);
        }
    }

    int64_t masks = 1 << things.size();
    vector<int64_t> steps(rows * columns * masks, -1);
    vector<int64_t> queue = {start * masks};
    steps[start * masks] = 0;

    for (size_t head = 0; head < queue.size(); head++) {
        int64_t state = queue[head];
        int64_t row = state / masks / columns;
        int64_t column = state / masks % columns;

        for (auto [stepRow, stepColumn] : {pair(0, 1), pair(1, 0), pair(0, -1), pair(-1, 0)}) {
            int64_t laterRow = row + stepRow;
            int64_t laterColumn = column + stepColumn;

            if (laterRow < 0 || laterRow >= rows || laterColumn < 0 || laterColumn >= columns) {
                continue;
            }

            char letter = field[laterRow][laterColumn];

            if (letter != '.' && letter != 'S') {
                continue;
            }

            int64_t change = laterRow == row ? 0 : crossed(things, min(row, laterRow), column);
            int64_t later = (laterRow * columns + laterColumn) * masks + (state % masks ^ change);

            if (steps[later] < 0) {
                steps[later] = steps[state] + 1;
                queue.push_back(later);
            }
        }
    }

    int64_t best = 0;

    for (int64_t mask = 0; mask < masks; mask++) {
        int64_t spent = steps[start * masks + mask];

        if (spent < 0) {
            continue;
        }

        int64_t value = -spent;

        for (size_t index = 0; index < things.size(); index++) {
            if ((mask >> index & 1) == 1) {
                value += prices[things[index].kind];
            }
        }

        best = max(best, value);
    }

    cout << best << '\n';
}
