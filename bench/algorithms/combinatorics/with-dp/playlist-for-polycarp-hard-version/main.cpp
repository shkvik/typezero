#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

using Row = vector<int64_t>;

// Puts one more song into the sets of so many songs with such times.
void take(Row& more, const Row& fewer, size_t time) {
    for (size_t sum = time; sum < more.size(); sum++) {
        more[sum] = (more[sum] + fewer[sum - time]) % modulo;
    }
}

// The orders of so many songs of each genre by the genre of the last one, where no neighbours are the same.
vector<vector<vector<array<int64_t, 3>>>> ordersOf(size_t a, size_t b, size_t c) {
    vector orders(a + 1, vector(b + 1, vector<array<int64_t, 3>>(c + 1)));

    for (size_t x = 0; x <= a; x++) {
        for (size_t y = 0; y <= b; y++) {
            for (size_t z = 0; z <= c; z++) {
                array<int64_t, 3>& own = orders[x][y][z];

                if (x + y + z == 1) {
                    own = {int64_t(x), int64_t(y), int64_t(z)};
                    continue;
                }
                if (x > 0) {
                    own[0] = (orders[x - 1][y][z][1] + orders[x - 1][y][z][2]) % modulo;
                }
                if (y > 0) {
                    own[1] = (orders[x][y - 1][z][0] + orders[x][y - 1][z][2]) % modulo;
                }
                if (z > 0) {
                    own[2] = (orders[x][y][z - 1][0] + orders[x][y][z - 1][1]) % modulo;
                }
            }
        }
    }

    return orders;
}

int main() {
    int64_t songs, total;
    cin >> songs >> total;
    array<vector<int64_t>, 3> lists;

    for (int64_t song = 0; song < songs; song++) {
        int64_t time, genre;
        cin >> time >> genre;
        lists[genre - 1].push_back(time);
    }

    size_t a = lists[0].size();
    size_t b = lists[1].size();
    size_t c = lists[2].size();
    vector<vector<Row>> both(a + 1, vector<Row>(b + 1, Row(total + 1)));
    vector<Row> alone(c + 1, Row(total + 1));
    both[0][0][0] = 1;
    alone[0][0] = 1;

    for (int64_t time : lists[0]) {
        for (size_t row = a; row >= 1; row--) {
            take(both[row][0], both[row - 1][0], time);
        }
    }

    for (int64_t time : lists[1]) {
        for (vector<Row>& row : both) {
            for (size_t column = b; column >= 1; column--) {
                take(row[column], row[column - 1], time);
            }
        }
    }

    for (int64_t time : lists[2]) {
        for (size_t row = c; row >= 1; row--) {
            take(alone[row], alone[row - 1], time);
        }
    }

    Factorials factorials(songs, modulo);
    auto orders = ordersOf(a, b, c);
    int64_t answer = 0;

    for (size_t x = 0; x <= a; x++) {
        for (size_t y = 0; y <= b; y++) {
            int64_t mixed = factorials.of(x) * factorials.of(y) % modulo;

            for (size_t z = 0; z <= c; z++) {
                int64_t own = (orders[x][y][z][0] + orders[x][y][z][1] + orders[x][y][z][2]) % modulo;

                if (own == 0) {
                    continue;
                }

                int64_t ways = 0;

                for (int64_t sum = 0; sum <= total; sum++) {
                    ways = (ways + both[x][y][sum] * alone[z][total - sum]) % modulo;
                }

                int64_t arranged = mixed * factorials.of(z) % modulo;
                answer = (answer + own * arranged % modulo * ways) % modulo;
            }
        }
    }

    cout << answer << '\n';
}
