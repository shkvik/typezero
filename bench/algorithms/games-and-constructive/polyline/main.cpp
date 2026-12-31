#include "../../shared/shared.hpp"

using namespace std;

struct Point {
    int64_t x;
    int64_t y;
};

bool isOutside(int64_t value, int64_t one, int64_t other) {
    return value <= min(one, other) || value >= max(one, other);
}

int segments(const array<Point, 3>& points) {
    auto [a, b, c] = points;

    if ((a.x == b.x && b.x == c.x) || (a.y == b.y && b.y == c.y)) {
        return 1;
    }

    for (int index = 0; index < 3; index++) {
        Point one = points[index];
        Point other = points[(index + 1) % 3];
        Point third = points[(index + 2) % 3];
        if ((one.x == other.x && isOutside(third.y, one.y, other.y)) ||
            (one.y == other.y && isOutside(third.x, one.x, other.x))) {
            return 2;
        }
    }

    return 3;
}

int main() {
    array<Point, 3> points;

    for (Point& point : points) {
        cin >> point.x >> point.y;
    }

    cout << segments(points) << '\n';
}
