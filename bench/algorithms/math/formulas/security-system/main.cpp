#include "../../../shared/shared.hpp"

using namespace std;

struct Point {
    int64_t x;
    int64_t y;
};

int64_t triangle(int64_t size) {
    return size <= 0 ? 0 : size * (size + 1) / 2;
}

int64_t distances(int64_t from, int64_t to, int64_t mark) {
    if (to <= from) {
        return 0;
    }
    if (from >= mark) {
        return triangle(to - mark) - triangle(from - mark);
    }
    if (to <= mark) {
        return triangle(mark - from - 1) - triangle(mark - to - 1);
    }

    return triangle(mark - from - 1) + triangle(to - mark);
}

struct Castle {
    int64_t size;
    Point low;
    Point high;

    array<Point, 4> sensors() const {
        return {low, high, Point{low.x, high.y}, Point{high.x, low.y}};
    }

    bool canFinish(Point from, const array<int64_t, 4>& left) const {
        array<int64_t, 4> needed;

        for (int index = 0; index < 4; index++) {
            needed[index] = spent(from, sensors()[index]);
        }
        if (needed[0] > left[0] || needed[1] > left[1] || needed[2] > left[2]) {
            return false;
        }

        int64_t width = max<int64_t>(0, high.x - max(from.x, low.x));
        int64_t height = max<int64_t>(0, high.y - max(from.y, low.y));
        int64_t flips = min(width * height, (left[2] - needed[2]) / 2);

        return needed[3] - 2 * flips <= left[3];
    }

    int64_t spent(Point place, Point sensor) const {
        int64_t sum = 0;

        for (Point corner : {low, Point{low.x, high.y}, high, Point{size, size}}) {
            if (corner.x > place.x) {
                sum +=
                    distances(place.x, corner.x, sensor.x) + (corner.x - place.x) * abs(place.y - sensor.y);
                place.x = corner.x;
            }
            if (corner.y > place.y) {
                sum +=
                    distances(place.y, corner.y, sensor.y) + (corner.y - place.y) * abs(place.x - sensor.x);
                place.y = corner.y;
            }
        }

        return sum;
    }
};

array<int64_t, 4> spend(array<int64_t, 4> left, const array<Point, 4>& sensors, Point next) {
    for (int index = 0; index < 4; index++) {
        left[index] -= abs(sensors[index].x - next.x) + abs(sensors[index].y - next.y);
    }

    return left;
}

int main() {
    int64_t size, limit, a, b, side;
    cin >> size >> limit >> a >> b >> side;
    Castle castle{size, {a, b}, {a + side - 1, b + side - 1}};
    array<Point, 4> sensors = castle.sensors();
    Point place{1, 1};
    array<int64_t, 4> left = {limit, limit, limit, limit};

    if (!castle.canFinish(place, left)) {
        cout << "Impossible\n";

        return 0;
    }

    string steps;

    while (place.x < size || place.y < size) {
        Point right{place.x + 1, place.y};
        array<int64_t, 4> spent = spend(left, sensors, right);

        if (place.x < size && castle.canFinish(right, spent)) {
            place = right;
            left = spent;
            steps += 'R';
        } else {
            place.y++;
            left = spend(left, sensors, place);
            steps += 'U';
        }
    }

    cout << steps << '\n';
}
