#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count;
    cin >> count;
    int64_t area = 0;
    int64_t left = INT64_MAX;
    int64_t bottom = INT64_MAX;
    int64_t right = 0;
    int64_t top = 0;

    for (int64_t index = 0; index < count; index++) {
        int64_t x1, y1, x2, y2;
        cin >> x1 >> y1 >> x2 >> y2;
        area += (x2 - x1) * (y2 - y1);
        left = min(left, x1);
        bottom = min(bottom, y1);
        right = max(right, x2);
        top = max(top, y2);
    }

    int64_t width = right - left;
    int64_t height = top - bottom;
    cout << (width == height && area == width * height ? "YES" : "NO") << '\n';
}
