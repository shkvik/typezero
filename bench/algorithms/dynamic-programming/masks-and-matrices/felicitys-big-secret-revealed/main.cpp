#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr size_t masks = 1 << 20;

int main() {
    size_t size;
    string bits;
    cin >> size >> bits;
    // The ways to come to a place with the set of numbers that are cut out; a number has up to five bits.
    vector<vector<int64_t>> rows(6, vector<int64_t>(masks));
    vector<int64_t> pending(masks);
    int64_t total = 0;

    for (size_t place = 0; place <= size; place++) {
        vector<int64_t>& arrived = rows[place % 6];

        for (int most = 1; most <= 20; most++) {
            total += arrived[(1 << most) - 1];
        }

        bool isKept = place > 0 && bits[place - 1] == '0';

        for (size_t mask = 0; mask < masks; mask++) {
            pending[mask] = isKept ? (pending[mask] + arrived[mask]) % modulo : arrived[mask];
        }

        pending[0]++;
        ranges::fill(arrived, 0);

        if (place == size || bits[place] == '0') {
            continue;
        }

        int value = 0;

        for (size_t length = 1; length <= 5 && place + length <= size; length++) {
            value = value * 2 + bits[place + length - 1] - '0';

            if (value > 20) {
                break;
            }

            vector<int64_t>& goal = rows[(place + length) % 6];

            for (size_t mask = 0; mask < masks; mask++) {
                if (pending[mask] > 0) {
                    int64_t& cell = goal[mask | 1 << (value - 1)];
                    cell = (cell + pending[mask]) % modulo;
                }
            }
        }
    }

    cout << total % modulo << '\n';
}
