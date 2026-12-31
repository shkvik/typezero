#include "../../../shared/shared.hpp"

using namespace std;

int64_t byCount(int64_t size, int64_t last, int64_t candies) {
    for (int64_t sweet = size; sweet >= 0; sweet--) {
        int64_t rest = (candies - 1) % (size + sweet) + 1;

        for (int64_t extra : {0, 1}) {
            int64_t inside = rest - last + extra;
            int64_t outside = sweet - inside;

            if (inside >= extra && inside <= last && outside >= 0 && outside <= size - last) {
                return sweet;
            }
        }
    }

    return -1;
}

int64_t byCircles(int64_t size, int64_t last, int64_t candies) {
    int64_t best = -1;

    for (int64_t circles = 0; circles * size <= candies; circles++) {
        for (int64_t extra : {0, 1}) {
            int64_t left = candies - circles * size - last + extra;

            if (left < extra) {
                continue;
            }

            int64_t sweet = (left + size - last) / (circles + 1);

            if (circles > 0) {
                sweet = min(sweet, (left - extra) / circles);
            }

            int64_t inside = left - circles * sweet;

            if (inside >= extra && inside <= last && sweet >= inside) {
                best = max(best, sweet);
            }
        }
    }

    return best;
}

int main() {
    int64_t size, from, to, candies;
    cin >> size >> from >> to >> candies;
    int64_t last = (to - from + size) % size + 1;
    cout << (size <= 2'000'000 ? byCount(size, last, candies) : byCircles(size, last, candies)) << '\n';
}
