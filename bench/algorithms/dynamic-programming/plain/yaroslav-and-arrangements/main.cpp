#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, values, most;
    cin >> size >> values >> most;
    vector<vector<int64_t>> choose(size + 1, vector<int64_t>(size + 1));

    for (int64_t row = 0; row <= size; row++) {
        choose[row][0] = 1;

        for (int64_t taken = 1; taken <= row; taken++) {
            choose[row][taken] = min(most + 1, choose[row - 1][taken - 1] + choose[row - 1][taken]);
        }
    }

    int64_t slotsMost = size / 2 + 1;
    vector none(size + 1, vector(slotsMost + 1, vector<int64_t>(most + 1)));
    // The ways by the numbers that are used, by the free places between them and by the number of
    // arrangements.
    vector ways = none;

    for (int64_t own = 1; 2 * own <= size; own++) {
        ways[own][own][1] = 1;
    }

    int64_t total = 0;
    bool isEmpty = false;

    for (int64_t level = 1; level < values && !isEmpty; level++) {
        vector later = none;
        isEmpty = true;

        for (int64_t used = 1; used <= size; used++) {
            for (int64_t slots = 1; slots <= min(slotsMost, size - used); slots++) {
                for (int64_t orders = 1; orders <= most; orders++) {
                    int64_t own = ways[used][slots][orders];

                    for (int64_t added = slots; own != 0 && used + added <= size; added++) {
                        int64_t product = orders * choose[added - 1][slots - 1];
                        int64_t rest = added - slots;

                        if (product > most || rest > slotsMost) {
                            break;
                        }
                        if (rest == 0) {
                            total = (total + own * (values - level)) % modulo;
                            continue;
                        }

                        int64_t& cell = later[used + added][rest][product];
                        cell = (cell + own) % modulo;
                        isEmpty = false;
                    }
                }
            }
        }

        ways = later;
    }

    cout << total << '\n';
}
