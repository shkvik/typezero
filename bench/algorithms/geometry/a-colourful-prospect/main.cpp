#include "../../shared/shared.hpp"

using namespace std;

struct Circle {
    int64_t x;
    int64_t y;
    int64_t radius;
};

struct Point {
    double x;
    double y;
};

vector<Point> meeting(const Circle& one, const Circle& other) {
    int64_t x = other.x - one.x;
    int64_t y = other.y - one.y;
    int64_t square = x * x + y * y;
    int64_t sum = one.radius + other.radius;
    int64_t difference = one.radius - other.radius;

    if (square == 0 || square > sum * sum || square < difference * difference) {
        return {};
    }

    int64_t own = one.radius * one.radius;
    double along = double(square + own - other.radius * other.radius) / double(2 * square);
    Point middle = {double(one.x) + along * double(x), double(one.y) + along * double(y)};

    if (square == sum * sum || square == difference * difference) {
        return {middle};
    }

    double aside = sqrt(max(0.0, double(own) / double(square) - along * along));

    return {
        {middle.x - aside * double(y), middle.y + aside * double(x)},
        {middle.x + aside * double(y), middle.y - aside * double(x)},
    };
}

void collect(vector<Point>& points, const vector<Point>& more) {
    for (const Point& point : more) {
        auto isNear = [&](const Point& other) {
            return abs(other.x - point.x) + abs(other.y - point.y) < 1e-7;
        };

        if (ranges::none_of(points, isNear)) {
            points.push_back(point);
        }
    }
}

int main() {
    int64_t size;
    cin >> size;
    vector<Circle> circles(size);

    for (Circle& circle : circles) {
        cin >> circle.x >> circle.y >> circle.radius;
    }

    vector<Point> all;
    vector<int64_t> parts(size);
    iota(parts.begin(), parts.end(), 0);
    int64_t arcs = 0;

    for (int64_t index = 0; index < size; index++) {
        vector<Point> own;

        for (int64_t other = 0; other < size; other++) {
            vector<Point> points = other == index ? vector<Point>() : meeting(circles[index], circles[other]);
            collect(own, points);

            if (!points.empty()) {
                ranges::replace(parts, int64_t(parts[index]), int64_t(parts[other]));
            }
        }

        arcs += own.size();
        collect(all, own);
    }

    cout << arcs - int64_t(all.size()) + int64_t(set<int64_t>(parts.begin(), parts.end()).size()) + 1 << '\n';
}
