#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t n, m, x, y, a, b;
    cin >> n >> m >> x >> y >> a >> b;
    int64_t divisor = gcd(a, b);
    int64_t times = min(n / (a / divisor), m / (b / divisor));
    int64_t width = times * (a / divisor);
    int64_t height = times * (b / divisor);
    int64_t left = clamp<int64_t>(x - (width + 1) / 2, 0, n - width);
    int64_t low = clamp<int64_t>(y - (height + 1) / 2, 0, m - height);
    cout << left << ' ' << low << ' ' << left + width << ' ' << low + height << '\n';
}
