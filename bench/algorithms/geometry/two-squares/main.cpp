#include "../../shared/shared.hpp"

using namespace std;

// The least and the largest coordinates of four points.
struct Box {
    int64_t left = 100;
    int64_t right = -100;
    int64_t low = 100;
    int64_t high = -100;
};

Box readBox() {
    Box box;

    for (int index = 0; index < 4; index++) {
        int64_t x, y;
        cin >> x >> y;
        box = {min(box.left, x), max(box.right, x), min(box.low, y), max(box.high, y)};
    }

    return box;
}

int main() {
    Box one = readBox();
    Box other = readBox();
    int64_t middle = (other.left + other.right) / 2;
    int64_t height = (other.low + other.high) / 2;
    bool isCommon = false;

    for (int64_t x = one.left; x <= one.right; x++) {
        for (int64_t y = one.low; y <= one.high; y++) {
            isCommon = isCommon || abs(x - middle) + abs(y - height) <= other.right - middle;
        }
    }

    cout << (isCommon ? "YES" : "NO") << '\n';
}
