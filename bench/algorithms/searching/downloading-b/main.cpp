#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1'000'000'000'000'000'000;

struct Pack {
    int64_t size;
    int64_t pace;
    int64_t price;
};

int64_t cheapest(int64_t bytes, int64_t time, int64_t pace, const Pack& first, const Pack& second) {
    int64_t best = far;

    for (int64_t count = 0;; count++) {
        int64_t loaded = min(bytes, count * first.size);
        int64_t left = bytes - loaded;
        int64_t rest = time - loaded * first.pace;
        int64_t paid = count * first.price;

        if (rest < 0) {
            break;
        }

        int64_t gain = pace - second.pace;

        if (left * pace <= rest) {
            best = min(best, paid);
        } else if (gain > 0) {
            int64_t needed = (left * pace - rest + gain - 1) / gain;

            if (needed <= left) {
                best = min(best, paid + (needed + second.size - 1) / second.size * second.price);
            }
        }
        if (left == 0) {
            break;
        }
    }

    return best;
}

int main() {
    int64_t bytes, time, pace;
    Pack one, other;
    cin >> bytes >> time >> pace;
    cin >> one.size >> one.pace >> one.price >> other.size >> other.pace >> other.price;
    int64_t best = min(cheapest(bytes, time, pace, one, other), cheapest(bytes, time, pace, other, one));
    cout << (best == far ? -1 : best) << '\n';
}
