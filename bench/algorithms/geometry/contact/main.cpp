#include "../../shared/shared.hpp"

using namespace std;

constexpr double nearZero = 1e-7;

struct Point {
    double x;
    double y;
};

using Side = array<Point, 2>;
using Body = vector<Point>;

double squared(Point a, Point b) {
    return (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
}

// A point after one side is laid on another; the sign says if the figure is turned over.
Point moved(Point point, const Side& from, const Side& to, double sign) {
    double x = point.x - from[0].x;
    double y = point.y - from[0].y;
    double sideX = from[1].x - from[0].x;
    double sideY = from[1].y - from[0].y;
    double newX = to[1].x - to[0].x;
    double newY = to[1].y - to[0].y;
    double length = sideX * sideX + sideY * sideY;
    double along = (x * sideX + y * sideY) / length;
    double aside = sign * (y * sideX - x * sideY) / length;

    return {to[0].x + along * newX - aside * newY, to[0].y + along * newY + aside * newX};
}

Body joined(Body points, const Body& extra) {
    for (Point own : extra) {
        if (ranges::none_of(points, [&](Point other) { return squared(own, other) < nearZero; })) {
            points.push_back(own);
        }
    }

    return points;
}

// All the ways to join a body to some points by two of them.
vector<Body> attached(const Body& points, const Body& body) {
    vector<Body> found;

    for (Point from : points) {
        for (Point to : points) {
            double length = squared(from, to);

            for (size_t first = 0; first < body.size(); first++) {
                for (size_t second = first + 1; second < body.size(); second++) {
                    if (length < nearZero || abs(length - squared(body[first], body[second])) >= nearZero) {
                        continue;
                    }

                    for (double sign : {1.0, -1.0}) {
                        Body extra;

                        for (Point own : body) {
                            extra.push_back(moved(own, {body[first], body[second]}, {from, to}, sign));
                        }

                        found.push_back(joined(points, extra));
                    }
                }
            }
        }
    }

    return found;
}

// The fewest points if the others are joined one after another in the given order.
size_t chain(const Body& points, vector<Body> others) {
    if (others.empty()) {
        return points.size();
    }

    Body following = others.front();
    others.erase(others.begin());
    size_t best = 9;

    for (const Body& body : attached(points, following)) {
        best = min(best, chain(body, others));
    }

    return best;
}

bool isClosed(const vector<double>& sides) {
    return 2 * ranges::max(sides) <= accumulate(sides.begin(), sides.end(), 0.0) + nearZero;
}

// If some distances of the bodies, one of each, can make a closed line.
bool canClose(const vector<Body>& bodies, vector<double> sides = {}) {
    if (sides.size() == bodies.size()) {
        return isClosed(sides);
    }

    const Body& body = bodies[sides.size()];

    for (size_t from = 0; from < body.size(); from++) {
        for (size_t to = from + 1; to < body.size(); to++) {
            vector<double> more = sides;
            more.push_back(sqrt(squared(body[from], body[to])));

            if (canClose(bodies, more)) {
                return true;
            }
        }
    }

    return false;
}

size_t bestOfThree(const vector<Body>& ships) {
    size_t best = canClose(ships) ? 6 : 7;

    for (int last = 0; last < 3; last++) {
        const Body& one = ships[(last + 1) % 3];
        const Body& other = ships[(last + 2) % 3];
        best = min({best, chain(one, {other}) + 2, chain(one, {other, ships[last]})});
    }

    return best;
}

size_t twoBodies(const Body& a, const Body& b, const Body& c, const Body& d) {
    vector<Body> others = attached(c, d);
    size_t best = 9;

    for (const Body& body : attached(a, b)) {
        if (canClose({body, c, d})) {
            best = min(best, body.size() + 3);
        }

        for (const Body& other : others) {
            best = min({best, body.size() + other.size() - 1, chain(body, {other})});
        }
    }

    return best;
}

// The places of the third corner, if a side of a ship is laid on the goal.
Body topsOf(const Body& ship, int side, const Side& goal) {
    Side own = {ship[side], ship[(side + 1) % 3]};
    Side back = {goal[1], goal[0]};
    Point top = ship[(side + 2) % 3];

    return {moved(top, own, goal, 1), moved(top, own, back, 1), moved(top, own, goal, -1),
            moved(top, own, back, -1)};
}

// Three ships stand around a triangle of their sides, the last one is joined to them.
size_t ringOf(const vector<Body>& ships, const Body& last) {
    size_t best = 9;

    for (int code = 0; code < 27; code++) {
        array<int, 3> sides = {code % 3, code / 3 % 3, code / 9};
        array<double, 3> squares;
        vector<double> lengths;

        for (int index = 0; index < 3; index++) {
            squares[index] = squared(ships[index][sides[index]], ships[index][(sides[index] + 1) % 3]);
            lengths.push_back(sqrt(squares[index]));
        }
        if (!isClosed(lengths)) {
            continue;
        }

        double x = (squares[0] + squares[2] - squares[1]) / (2 * lengths[0]);
        Point p = {0, 0};
        Point q = {lengths[0], 0};
        Point r = {x, sqrt(max(0.0, squares[2] - x * x))};

        for (Point first : topsOf(ships[0], sides[0], {p, q})) {
            for (Point second : topsOf(ships[1], sides[1], {q, r})) {
                for (Point third : topsOf(ships[2], sides[2], {r, p})) {
                    best = min(best, chain(joined({p, q, r}, {first, second, third}), {last}));
                }
            }
        }
    }

    return best;
}

int main() {
    vector<Body> ships(4, Body(3));

    for (Body& ship : ships) {
        for (Point& point : ship) {
            cin >> point.x >> point.y;
        }
    }

    size_t best = canClose(ships) ? 8 : 9;

    for (int first = 0; first < 4; first++) {
        vector<Body> others = ships;
        others.erase(others.begin() + first);
        best = min({best, bestOfThree(others) + 2, ringOf(others, ships[first])});

        for (int second = first; second < 3; second++) {
            vector<Body> rest = others;
            rest.erase(rest.begin() + second);
            best = min(best, chain(ships[first], {others[second], rest[0], rest[1]}));
            best = min(best, chain(ships[first], {others[second], rest[1], rest[0]}));
            best = min(best, twoBodies(ships[first], others[second], rest[0], rest[1]));
        }
    }

    cout << best << '\n';
}
