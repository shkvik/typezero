#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t length;
    cin >> length;
    vector<int64_t> limits = readInts(26);
    int64_t width = length / 2 + 3;
    int64_t cells = width * width;
    // The strings by the two last letters (0 is any other one) and the counts of the letters 1 and 2.
    vector<vector<int64_t>> ways(9, vector<int64_t>(cells));

    for (int state = 0; state < 9; state++) {
        array<int64_t, 3> counts = {};
        counts[state / 3]++;
        counts[state % 3]++;
        ways[state][counts[1] * width + counts[2]] = array{1, 24, 576}[counts[0]];
    }

    for (int64_t size = 3; size <= length; size++) {
        vector<vector<int64_t>> later(9, vector<int64_t>(cells));

        for (int state = 0; state < 9; state++) {
            int middle = state / 3;
            int last = state % 3;
            int64_t shift = array<int64_t, 3>{0, width, 1}[last];
            vector<int64_t>& row = later[state];

            for (int before = 0; before < 3; before++) {
                int64_t factor = array{24, 1, 1}[last] - (before == last ? 1 : 0);
                const vector<int64_t>& source = ways[before * 3 + middle];

                if (factor == 0) {
                    continue;
                }

                for (int64_t x = 0; x < width && x <= size; x++) {
                    for (int64_t y = 0; y < width && x + y <= size; y++) {
                        int64_t cell = x * width + y;

                        if (source[cell] > 0 && cell + shift < cells) {
                            row[cell + shift] += source[cell] * factor;
                        }
                    }
                }
            }

            for (int64_t& own : row) {
                own %= modulo;
            }
        }

        ways = later;
    }

    // The sums over all the counts that are not less than the given ones.
    vector<int64_t> sums(cells);
    auto above = [&](int64_t x, int64_t y) {
        return x < width && y < width ? sums[x * width + y] : 0;
    };

    for (int64_t x = width - 1; x >= 0; x--) {
        for (int64_t y = width - 1; y >= 0; y--) {
            int64_t sum = above(x, y + 1) + above(x + 1, y) - above(x + 1, y + 1) + modulo;

            for (const vector<int64_t>& row : ways) {
                sum += row[x * width + y];
            }

            sums[x * width + y] = sum % modulo;
        }
    }

    int64_t total = sums[0];

    for (size_t index = 0; index < limits.size(); index++) {
        total += modulo - above(limits[index] + 1, 0);

        for (size_t other = index + 1; other < limits.size(); other++) {
            total += above(limits[index] + 1, limits[other] + 1);
        }
    }

    cout << total % modulo << '\n';
}
