#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, x, y;
    cin >> a >> b >> x >> y;
    int64_t width = x / gcd(x, y);
    int64_t height = y / gcd(x, y);
    int64_t times = min(a / width, b / height);
    cout << times * width << ' ' << times * height << '\n';
}
