#include "../../../shared/shared.hpp"

using namespace std;

int64_t cube(int64_t side) {
    return side * side * side;
}

// The most blocks and the largest volume with them, if the volume is not above the given one.
pair<int64_t, int64_t> build(int64_t most) {
    if (most == 0) {
        return {0, 0};
    }

    int64_t side = max<int64_t>(1, int64_t(cbrt(double(most))) - 1);

    while (cube(side + 1) <= most) {
        side++;
    }

    auto [blocks, volume] = build(most - cube(side));
    pair<int64_t, int64_t> best = {blocks + 1, volume + cube(side)};

    if (side > 1) {
        auto [others, whole] = build(cube(side) - 1 - cube(side - 1));
        best = max(best, {others + 1, whole + cube(side - 1)});
    }

    return best;
}

int main() {
    int64_t most;
    cin >> most;
    auto [blocks, volume] = build(most);
    cout << blocks << ' ' << volume << '\n';
}
