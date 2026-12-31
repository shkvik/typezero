#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t boxes, wanted;
    cin >> boxes >> wanted;
    vector<int64_t> flowers = readInts(boxes);
    int64_t share = 1;

    for (int64_t index = 1; index < boxes; index++) {
        share = share * power(index, modulo - 2, modulo) % modulo;
    }

    int64_t ways = 0;

    for (int64_t mask = 0; mask < 1 << boxes; mask++) {
        int64_t rest = wanted;
        int64_t own = share;

        for (int64_t index = 0; index < boxes; index++) {
            if ((mask >> index & 1) == 1) {
                rest -= flowers[index] + 1;
                own = -own;
            }
        }
        if (rest < 0) {
            continue;
        }

        for (int64_t index = 1; index < boxes; index++) {
            own = own * ((rest + index) % modulo) % modulo;
        }

        ways += own;
    }

    cout << (ways % modulo + modulo) % modulo << '\n';
}
