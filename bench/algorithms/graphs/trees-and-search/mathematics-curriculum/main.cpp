#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, depth, wanted, modulo;
    cin >> size >> depth >> wanted >> modulo;
    int64_t width = size / 2 + 2;

    if (wanted >= width) {
        cout << 0 << '\n';

        return 0;
    }

    vector<vector<int64_t>> choose(size + 1, vector<int64_t>(size + 1));

    for (int64_t row = 0; row <= size; row++) {
        choose[row][0] = 1 % modulo;

        for (int64_t taken = 1; taken <= row; taken++) {
            choose[row][taken] = (choose[row - 1][taken - 1] + choose[row - 1][taken]) % modulo;
        }
    }

    // The orders of so many numbers, by the numbers on the level.
    vector<vector<int64_t>> ways(size + 1, vector<int64_t>(width));
    int64_t factorial = 1 % modulo;
    ways[0][0] = factorial;

    for (int64_t length = 1; length <= size; length++) {
        factorial = factorial * length % modulo;
        ways[length][1] = factorial;
    }

    for (int64_t level = 2; level <= depth; level++) {
        vector<vector<int64_t>> later(size + 1, vector<int64_t>(width));
        later[0][0] = 1 % modulo;

        for (int64_t length = 1; length <= size; length++) {
            for (int64_t before = 0; before < length; before++) {
                int64_t after = length - 1 - before;

                for (int64_t some = 0; some <= (before + 1) / 2; some++) {
                    int64_t first = ways[before][some] * choose[length - 1][before] % modulo;

                    if (first == 0) {
                        continue;
                    }

                    for (int64_t other = 0; other <= min((after + 1) / 2, width - 1 - some); other++) {
                        later[length][some + other] += first * ways[after][other] % modulo;
                    }
                }
            }

            for (int64_t& cell : later[length]) {
                cell %= modulo;
            }
        }

        ways = later;
    }

    cout << ways[size][wanted] << '\n';
}
