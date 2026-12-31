#include "../../shared/shared.hpp"

using namespace std;

struct Sheet {
    int64_t x1;
    int64_t y1;
    int64_t x2;
    int64_t y2;

    Sheet common(const Sheet& other) const {
        return {max(x1, other.x1), max(y1, other.y1), min(x2, other.x2), min(y2, other.y2)};
    }

    int64_t area() const {
        return max<int64_t>(0, x2 - x1) * max<int64_t>(0, y2 - y1);
    }
};

Sheet readSheet() {
    Sheet sheet;
    cin >> sheet.x1 >> sheet.y1 >> sheet.x2 >> sheet.y2;

    return sheet;
}

int main() {
    Sheet white = readSheet();
    Sheet first = white.common(readSheet());
    Sheet second = white.common(readSheet());
    int64_t hidden = first.area() + second.area() - first.common(second).area();
    cout << (white.area() > hidden ? "YES" : "NO") << '\n';
}
