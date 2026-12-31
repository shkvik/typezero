#include "../../../shared/shared.hpp"

using namespace std;

// A point without signs and with its coordinates in order: all the others behave in the same way.
using Point = array<int64_t, 4>;

constexpr int64_t smallMoves = 7;

int64_t limitOf(int64_t moves) {
    return moves * (moves + 1) / 2;
}

int64_t total(const Point& point) {
    return point[0] + point[1] + point[2] + point[3];
}

// The points that a move of such a length can come from.
vector<Point> neighbours(const Point& point, int64_t length) {
    vector<Point> result;

    for (int place = 0; place < 4; place++) {
        for (int64_t step : {length, -length}) {
            Point other = point;
            other[place] = abs(other[place] + step);
            ranges::sort(other);
            result.push_back(other);
        }
    }

    return result;
}

bool isBad(const Point& point, int64_t moves, const set<Point>& before) {
    return ranges::all_of(neighbours(point, moves), [&](const Point& other) {
        return total(other) > limitOf(moves - 1) || before.contains(other);
    });
}

vector<Point> smallPoints(int64_t moves) {
    int64_t limit = limitOf(moves);
    vector<Point> points;

    for (int64_t a = 0; 4 * a <= limit; a++) {
        for (int64_t b = a; a + 3 * b <= limit; b++) {
            for (int64_t c = b; a + b + 2 * c <= limit; c++) {
                for (int64_t d = c; a + b + c + d <= limit; d++) {
                    if ((a + b + c + d) % 2 == limit % 2) {
                        points.push_back({a, b, c, d});
                    }
                }
            }
        }
    }

    return points;
}

// For each number of moves the near points that can not be reached with it, though their sums are right.
vector<set<Point>> badSets(int64_t most) {
    vector<set<Point>> sets(1);

    for (int64_t moves = 1; moves <= most; moves++) {
        const set<Point>& before = sets.back();
        vector<Point> points;

        if (moves <= smallMoves) {
            points = smallPoints(moves);
        } else {
            for (const Point& point : before) {
                ranges::copy(neighbours(point, moves), back_inserter(points));
            }
        }

        set<Point> bad;

        for (const Point& point : points) {
            if (total(point) <= limitOf(moves) && isBad(point, moves, before)) {
                bad.insert(point);
            }
        }

        sets.push_back(bad);
    }

    return sets;
}

// How many points of the box are the same as this one.
int64_t images(const Point& point, const vector<int64_t>& sides) {
    Point turned = point;
    int64_t found = 0;

    do {
        found += ranges::equal(turned, sides, less_equal()) ? 1 : 0;
    } while (ranges::next_permutation(turned).found);

    return found << ranges::count_if(point, [](int64_t size) { return size > 0; });
}

int64_t firstMoves(int64_t sum, int64_t from) {
    while (limitOf(from) < sum || limitOf(from) % 2 != sum % 2) {
        from++;
    }

    return from;
}

int main() {
    vector<int64_t> sides = readInts(4);
    int64_t most = sumOf(sides);
    vector<int64_t> counts = {1};

    for (int64_t side : sides) {
        vector<int64_t> later(counts.size() + side);

        for (size_t sum = 0; sum < counts.size(); sum++) {
            for (int64_t size = 0; size <= side; size++) {
                later[sum + size] += size == 0 ? counts[sum] : 2 * counts[sum];
            }
        }

        counts = later;
    }

    int64_t result = 0;

    for (size_t sum = 0; sum < counts.size(); sum++) {
        result += counts[sum] * firstMoves(sum, 0);
    }

    vector<set<Point>> sets = badSets(firstMoves(most, 0) + 12);

    for (int64_t moves = 0; moves < ssize(sets); moves++) {
        for (const Point& point : sets[moves]) {
            int64_t sum = total(point);

            if (sum > most || firstMoves(sum, 0) != moves) {
                continue;
            }

            int64_t same = images(point, sides);
            int64_t real = moves;

            while (same > 0 && real < ssize(sets) && sets[real].contains(point)) {
                real = firstMoves(sum, real + 1);
            }

            result += same * (real - moves);
        }
    }

    cout << result << '\n';
}
