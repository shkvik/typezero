#include "../../shared/shared.hpp"

using namespace std;

struct Ring {
    int64_t x;
    int64_t y;
    int64_t inner;
    int64_t outer;

    // If a circle whose center is so far away does not meet the ring.
    bool isApart(int64_t squared, int64_t radius) const {
        int64_t around = radius - outer;
        int64_t inside = inner - radius;

        return squared >= (radius + outer) * (radius + outer) ||
               (around >= 0 && around * around >= squared) || (inside >= 0 && inside * inside >= squared);
    }
};

int main() {
    Ring one, other;
    cin >> one.x >> one.y >> one.inner >> one.outer >> other.x >> other.y >> other.inner >> other.outer;
    int64_t squared = (one.x - other.x) * (one.x - other.x) + (one.y - other.y) * (one.y - other.y);
    int64_t contours = 0;

    for (int64_t radius : {one.inner, one.outer}) {
        contours += other.isApart(squared, radius) ? 1 : 0;
    }

    for (int64_t radius : {other.inner, other.outer}) {
        contours += one.isApart(squared, radius) ? 1 : 0;
    }

    cout << contours << '\n';
}
