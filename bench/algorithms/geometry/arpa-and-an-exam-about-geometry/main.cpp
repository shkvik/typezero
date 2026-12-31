#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t ax, ay, bx, by, cx, cy;
    cin >> ax >> ay >> bx >> by >> cx >> cy;
    auto squared = [](int64_t x, int64_t y) {
        return x * x + y * y;
    };

    bool isLine = (bx - ax) * (cy - by) == (by - ay) * (cx - bx);
    cout << (squared(ax - bx, ay - by) == squared(bx - cx, by - cy) && !isLine ? "Yes" : "No") << '\n';
}
