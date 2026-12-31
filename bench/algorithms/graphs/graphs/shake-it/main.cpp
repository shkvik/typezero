#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr int64_t most = 52;

// The worlds by the number of changes and the size of the least cut.
struct Worlds {
    int64_t changes;
    vector<vector<int64_t>> worlds;
    // The worlds with a cut of this size or a larger one.
    vector<vector<int64_t>> suffixes;
    vector<int64_t> inverses = {};

    // The ways to make a pair of worlds in a row in place of an edge, by the size of the least cut.
    vector<int64_t> pairs(int64_t used) const {
        vector<int64_t> result(most + 1);

        for (int64_t size = 1; size < most; size++) {
            for (int64_t first = 0; first < used; first++) {
                result[size] =
                    (result[size] + suffixes[first][size] * suffixes[used - 1 - first][size]) % modulo;
            }
        }

        return result;
    }

    // Adds some worlds of so many kinds, each with such changes and such a cut, next to each other.
    void take(int64_t used, int64_t size, int64_t kinds) {
        for (int64_t row = changes; row >= used; row--) {
            for (int64_t column = most - 1; column > size; column--) {
                int64_t choices = 1;
                int64_t total = worlds[row][column];

                for (int64_t copies = 1; copies * used <= row && copies * size < column; copies++) {
                    choices = choices * ((kinds + copies - 1) % modulo) % modulo;
                    choices = choices * inverses[copies] % modulo;
                    total = (total + choices * worlds[row - copies * used][column - copies * size]) % modulo;
                }

                worlds[row][column] = total;
            }
        }
    }

    void closeRow(int64_t row) {
        for (int64_t size = most - 1; size >= 0; size--) {
            suffixes[row][size] = (suffixes[row][size + 1] + worlds[row][size]) % modulo;
        }
    }
};

int main() {
    int64_t changes, cut;
    cin >> changes >> cut;
    Worlds all{changes, vector<vector<int64_t>>(changes + 1, vector<int64_t>(most)),
               vector<vector<int64_t>>(changes + 1, vector<int64_t>(most + 1))};
    for (int64_t index = 0; index < most; index++) {
        all.inverses.push_back(power(index, modulo - 2, modulo));
    }

    all.worlds[0][1] = 1;
    all.closeRow(0);

    for (int64_t used = 1; used <= changes; used++) {
        vector<int64_t> pairs = all.pairs(used);

        for (int64_t size = 1; size < most - 1; size++) {
            int64_t kinds = (pairs[size] - pairs[size + 1] + modulo) % modulo;

            if (kinds != 0) {
                all.take(used, size, kinds);
            }
        }

        all.closeRow(used);
    }

    cout << all.worlds[changes][cut] << '\n';
}
