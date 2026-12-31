#include "../../../shared/shared.hpp"

using namespace std;

using Point = pair<int64_t, int64_t>;

bool isAlone(const vector<Point>& others) {
    int64_t left = 100;
    int64_t right = 0;
    int64_t low = 100;
    int64_t high = 0;

    for (auto [x, y] : others) {
        left = min(left, x);
        right = max(right, x);
        low = min(low, y);
        high = max(high, y);
    }

    auto isOnSide = [&](Point point) {
        auto [x, y] = point;

        return x == left || x == right || y == low || y == high;
    };

    return right - left == high - low && ranges::all_of(others, isOnSide);
}

int main() {
    int64_t size;
    cin >> size;
    vector<Point> points(4 * size + 1);

    for (auto& [x, y] : points) {
        cin >> x >> y;
    }

    for (size_t index = 0; index < points.size(); index++) {
        vector<Point> others = points;
        others.erase(others.begin() + index);

        if (isAlone(others)) {
            cout << points[index].first << ' ' << points[index].second << '\n';

            return 0;
        }
    }
}
