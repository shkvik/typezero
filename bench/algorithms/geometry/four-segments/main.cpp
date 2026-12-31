#include "../../shared/shared.hpp"

using namespace std;

using Segment = array<int64_t, 4>;

int main() {
    vector<Segment> segments;
    Segment box = {INT64_MAX, INT64_MAX, INT64_MIN, INT64_MIN};

    for (int index = 0; index < 4; index++) {
        int64_t x1, y1, x2, y2;
        cin >> x1 >> y1 >> x2 >> y2;
        segments.push_back({min(x1, x2), min(y1, y2), max(x1, x2), max(y1, y2)});
        box = {min(box[0], segments[index][0]), min(box[1], segments[index][1]),
               max(box[2], segments[index][2]), max(box[3], segments[index][3])};
    }

    auto [x1, y1, x2, y2] = box;
    array<Segment, 4> sides = {{{x1, y1, x2, y1}, {x1, y2, x2, y2}, {x1, y1, x1, y2}, {x2, y1, x2, y2}}};
    bool isWhole =
        x1 < x2 && y1 < y2 &&
        ranges::all_of(sides, [&](const Segment& side) { return ranges::contains(segments, side); });
    cout << (isWhole ? "YES" : "NO") << '\n';
}
