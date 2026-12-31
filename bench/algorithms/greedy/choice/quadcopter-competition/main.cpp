#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x1, y1, x2, y2;
    cin >> x1 >> y1 >> x2 >> y2;
    int64_t width = max<int64_t>(1, abs(x1 - x2)) + 1;
    int64_t height = max<int64_t>(1, abs(y1 - y2)) + 1;
    cout << 2 * (width + height) << '\n';
}
