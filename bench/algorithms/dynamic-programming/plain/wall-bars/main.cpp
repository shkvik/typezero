#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'009;

// The ways by the last bar that can be reached or not and by the distances to the last bars of the other
// poles.
struct Ways {
    int64_t width;
    vector<int64_t> cells;

    explicit Ways(int64_t width) : width(width), cells(2 * width * width * width) {}

    int64_t& at(int64_t isOn, int64_t a, int64_t b, int64_t c) {
        return cells[((isOn * width + a) * width + b) * width + c];
    }

    void add(int64_t isOn, int64_t a, int64_t b, int64_t c, int64_t ways) {
        at(isOn, a, b, c) = (at(isOn, a, b, c) + ways) % modulo;
    }
};

int main() {
    int64_t height, reach;
    cin >> height >> reach;
    Ways ways(reach + 1);
    ways.at(1, 0, 0, 0) = 1;

    for (int64_t bar = 0; bar < height; bar++) {
        Ways later(reach + 1);

        for (int64_t isOn = 0; isOn < 2; isOn++) {
            for (int64_t a = 0; a <= reach; a++) {
                for (int64_t b = a; b <= reach; b++) {
                    for (int64_t c = b; c <= reach; c++) {
                        int64_t own = ways.at(isOn, a, b, c);

                        if (own == 0) {
                            continue;
                        }

                        int64_t nearA = min(reach, a + 1);
                        int64_t nearB = min(reach, b + 1);
                        int64_t nearC = min(reach, c + 1);
                        later.add(isOn, nearA, nearB, nearC, own);
                        array<array<int64_t, 3>, 3> moves = {
                            {{a, nearB, nearC}, {b, nearA, nearC}, {c, nearA, nearB}}};
                        for (auto [gap, low, high] : moves) {
                            int64_t isNear = gap < reach ? 1 : 0;

                            if (isOn == 1) {
                                later.add(isNear, 1, low, high, own);
                            } else {
                                later.add(isNear, low, high, reach, own);
                            }
                        }
                    }
                }
            }
        }

        ways = later;
    }

    cout << (sumOf(ways.cells) - ways.at(0, reach, reach, reach)) % modulo << '\n';
}
