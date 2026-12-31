#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, wanted;
    cin >> size >> wanted;
    Factorials factorials(size, modulo);
    // The ways to fill some good places; bit 1 of a state is the value of the place, bit 0 is the next one.
    vector<array<int64_t, 4>> ways(size + 2);
    ways[0][0] = 1;

    for (int64_t place = 1; place <= size; place++) {
        vector<array<int64_t, 4>> later(size + 2);

        for (int64_t good = 0; good < place; good++) {
            for (int state = 0; state < 4; state++) {
                int64_t own = ways[good][state];
                int shifted = (state & 1) * 2;
                later[good][shifted] = (later[good][shifted] + own) % modulo;

                if (place > 1 && (state & 2) == 0) {
                    later[good + 1][shifted] = (later[good + 1][shifted] + own) % modulo;
                }
                if (place < size) {
                    later[good + 1][shifted + 1] = (later[good + 1][shifted + 1] + own) % modulo;
                }
            }
        }

        ways = later;
    }

    int64_t result = 0;

    for (int64_t good = wanted; good <= size; good++) {
        int64_t chosen = accumulate(ways[good].begin(), ways[good].end(), int64_t(0)) % modulo;
        int64_t part =
            chosen * factorials.of(size - good) % modulo * factorials.choose(good, wanted) % modulo;
        result += (good - wanted) % 2 == 0 ? part : modulo - part;
    }

    cout << result % modulo << '\n';
}
