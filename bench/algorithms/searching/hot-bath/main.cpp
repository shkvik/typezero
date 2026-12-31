#include "../../shared/shared.hpp"

using namespace std;

struct Mix {
    int64_t cold;
    int64_t hot;
    int64_t extra;

    int64_t total() const {
        return cold + hot;
    }

    bool isBetter(const Mix& other) const {
        int64_t difference = extra * other.total() - other.extra * total();

        return difference < 0 || (difference == 0 && total() > other.total());
    }
};

Mix bestMix(int64_t t1, int64_t t2, int64_t x1, int64_t x2, int64_t t0) {
    int64_t below = t0 - t1;
    int64_t above = t2 - t0;

    if (above == 0 && below == 0) {
        return {x1, x2, 0};
    }
    if (below == 0) {
        return {x1, 0, 0};
    }

    Mix found{0, x2, above * x2};

    for (int64_t cold = 1; cold <= x1 && above > 0; cold++) {
        int64_t hot = (cold * below + above - 1) / above;

        if (hot > x2) {
            break;
        }

        Mix mix{cold, hot, above * hot - below * cold};

        if (mix.isBetter(found)) {
            found = mix;
        }
    }

    return found;
}

int main() {
    int64_t t1, t2, x1, x2, t0;
    cin >> t1 >> t2 >> x1 >> x2 >> t0;
    Mix mix = bestMix(t1, t2, x1, x2, t0);
    cout << mix.cold << ' ' << mix.hot << '\n';
}
