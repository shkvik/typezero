#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t balls, groups;
    cin >> balls >> groups;
    int64_t size = max<int64_t>(2, bit_ceil(size_t(groups) + 1));
    Series series(2 * size, modulo);
    // The ways for so many balls and for one ball less, by the number of groups.
    vector<int64_t> now(size);
    vector<int64_t> before(size);
    now[0] = 1;
    now[1] = 1;
    before[0] = 1;

    for (int bit = int(bit_width(uint64_t(balls))) - 2; bit >= 0; bit--) {
        vector<int64_t> square = series.product(now, now, size);
        vector<int64_t> old = series.product(before, before, size);
        vector<int64_t> both = series.product(now, before, size);

        for (int64_t place = 0; place < size; place++) {
            int64_t shifted = at(old, place - 1);
            now[place] = (square[place] + shifted) % modulo;
            before[place] = (2 * both[place] - old[place] - shifted + 2 * modulo) % modulo;
        }
        if ((balls >> bit & 1) == 1) {
            vector<int64_t> longer(size);

            for (int64_t place = 0; place < size; place++) {
                longer[place] = (now[place] + at(now, place - 1) + at(before, place - 1)) % modulo;
            }

            before = exchange(now, longer);
        }
    }

    for (int64_t place = 1; place <= groups; place++) {
        cout << now[place] << ' ';
    }
}
