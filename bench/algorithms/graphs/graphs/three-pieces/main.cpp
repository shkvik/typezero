#include "../../../shared/shared.hpp"

using namespace std;

// A move costs this much and a change of the piece one more, so that both fit into one number.
constexpr int64_t step = 1'000'000;
constexpr int64_t never = 1'000'000'000'000;

// The knight, the bishop and the rook.
bool canMove(int64_t piece, int64_t rows, int64_t columns) {
    switch (piece) {
    case 0:
        return rows * columns == 2;
    case 1:
        return rows == columns;
    default:
        return rows == 0 || columns == 0;
    }
}

// The least costs between all the squares with all the pieces.
vector<vector<int64_t>> distances(int64_t size) {
    int64_t all = size * size * 3;
    vector<vector<int64_t>> table(all, vector<int64_t>(all, never));

    for (int64_t from = 0; from < all; from++) {
        for (int64_t to = 0; to < all; to++) {
            int64_t square = from / 3;
            int64_t other = to / 3;

            if (square == other) {
                table[from][to] = from == to ? 0 : step + 1;
            } else if (from % 3 == to % 3 && canMove(from % 3, abs(square / size - other / size),
                                                     abs(square % size - other % size))) {
                table[from][to] = step;
            }
        }
    }

    for (int64_t middle = 0; middle < all; middle++) {
        for (int64_t from = 0; from < all; from++) {
            int64_t first = table[from][middle];

            if (first == never) {
                continue;
            }

            for (int64_t to = 0; to < all; to++) {
                table[from][to] = min(table[from][to], first + table[middle][to]);
            }
        }
    }

    return table;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> places(size * size);

    for (int64_t place = 0; place < size * size; place++) {
        int64_t value;
        cin >> value;
        places[value - 1] = place;
    }

    vector<vector<int64_t>> table = distances(size);
    array<int64_t, 3> costs = {};

    for (int64_t index = 1; index < size * size; index++) {
        array<int64_t, 3> later = {never, never, never};

        for (int64_t before = 0; before < 3; before++) {
            for (int64_t piece = 0; piece < 3; piece++) {
                later[piece] =
                    min(later[piece],
                        costs[before] + table[places[index - 1] * 3 + before][places[index] * 3 + piece]);
            }
        }

        costs = later;
    }

    int64_t cost = min({costs[0], costs[1], costs[2]});
    cout << cost / step << ' ' << cost % step << '\n';
}
