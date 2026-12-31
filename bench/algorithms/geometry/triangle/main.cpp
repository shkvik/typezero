#include "../../shared/shared.hpp"

using namespace std;

bool isRight(const vector<int64_t>& points) {
    auto squared = [&](int one, int other) {
        int64_t x = points[2 * one] - points[2 * other];
        int64_t y = points[2 * one + 1] - points[2 * other + 1];

        return x * x + y * y;
    };

    array<int64_t, 3> sides = {squared(0, 1), squared(1, 2), squared(0, 2)};
    ranges::sort(sides);

    return sides[0] > 0 && sides[0] + sides[1] == sides[2];
}

int main() {
    vector<int64_t> points = readInts(6);

    if (isRight(points)) {
        cout << "RIGHT\n";

        return 0;
    }

    for (int64_t& coordinate : points) {
        for (int64_t step : {1, -2}) {
            coordinate += step;

            if (isRight(points)) {
                cout << "ALMOST\n";

                return 0;
            }
        }

        coordinate++;
    }

    cout << "NEITHER\n";
}
