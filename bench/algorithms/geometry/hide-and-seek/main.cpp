#include "../../shared/shared.hpp"

using namespace std;

constexpr double nearZero = 1e-8;

struct Point {
    double x;
    double y;
};

istream& operator>>(istream& input, Point& point) {
    return input >> point.x >> point.y;
}

struct Line {
    Point from;
    Point to;

    double cross(Point point) const {
        return (to.x - from.x) * (point.y - from.y) - (to.y - from.y) * (point.x - from.x);
    }

    int side(Point point) const {
        double value = cross(point);

        return abs(value) < nearZero ? 0 : value > 0 ? 1 : -1;
    }

    // If a point is inside of the box of the line.
    bool has(Point point) const {
        return point.x >= min(from.x, to.x) - nearZero && point.x <= max(from.x, to.x) + nearZero &&
               point.y >= min(from.y, to.y) - nearZero && point.y <= max(from.y, to.y) + nearZero;
    }

    bool crosses(const Line& other) const {
        int first = side(other.from);
        int second = side(other.to);

        if (first == 0 && second == 0) {
            return has(other.from) || has(other.to) || other.has(from);
        }

        return first * second <= 0 && other.side(from) * other.side(to) <= 0;
    }
};

bool canSee(Point victor, Point peter, const Line& wall, const Line& mirror) {
    int first = mirror.side(victor);
    int second = mirror.side(peter);
    Line direct = {victor, peter};

    if (!direct.crosses(wall) && ((first == 0 && second == 0) || !direct.crosses(mirror))) {
        return true;
    }
    if (first == 0 || first != second) {
        return false;
    }

    double wide = mirror.to.x - mirror.from.x;
    double high = mirror.to.y - mirror.from.y;
    auto along = [&](Point point) {
        return ((point.x - mirror.from.x) * wide + (point.y - mirror.from.y) * high) /
               (wide * wide + high * high);
    };

    double own = abs(mirror.cross(victor));
    double other = abs(mirror.cross(peter));
    double place = (along(victor) * other + along(peter) * own) / (own + other);
    Point middle = {mirror.from.x + wide * place, mirror.from.y + high * place};
    bool isInside = place >= -nearZero && place <= 1 + nearZero;

    return isInside && !Line{victor, middle}.crosses(wall) && !Line{peter, middle}.crosses(wall);
}

int main() {
    Point victor, peter;
    Line wall, mirror;
    cin >> victor >> peter >> wall.from >> wall.to >> mirror.from >> mirror.to;
    cout << (canSee(victor, peter, wall, mirror) ? "YES" : "NO") << '\n';
}
