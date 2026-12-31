#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t never = 1'000'000;

int main() {
    int64_t size;
    cin >> size;
    int64_t evens = size / 2;
    // The least complexity by the parity of the last bulb and the number of even ones.
    array<vector<int64_t>, 2> none = {vector<int64_t>(evens + 1, never), vector<int64_t>(evens + 1, never)};
    array<vector<int64_t>, 2> best = none;
    best[0][0] = 0;
    best[1][0] = 0;

    for (int64_t bulb : readInts(size)) {
        array<vector<int64_t>, 2> later = none;

        for (int64_t parity = 0; parity < 2; parity++) {
            if (bulb != 0 && bulb % 2 != parity) {
                continue;
            }

            for (int64_t used = 1 - parity; used <= evens; used++) {
                int64_t before = used - 1 + parity;
                later[parity][used] = min(best[parity][before], best[1 - parity][before] + 1);
            }
        }

        best = later;
    }

    cout << min(best[0][evens], best[1][evens]) << '\n';
}
