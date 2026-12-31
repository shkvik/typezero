#include "../../../shared/shared.hpp"

using namespace std;

int64_t band(int64_t value, int64_t size) {
    return value >= 0 ? value / size : -((-value + size - 1) / size);
}

int main() {
    int64_t a, b, x1, y1, x2, y2;
    cin >> a >> b >> x1 >> y1 >> x2 >> y2;
    int64_t sums = abs(band(x1 + y1, 2 * a) - band(x2 + y2, 2 * a));
    int64_t differences = abs(band(x1 - y1, 2 * b) - band(x2 - y2, 2 * b));
    cout << max(sums, differences) << '\n';
}
