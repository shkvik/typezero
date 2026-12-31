#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x1, y1, x2, y2, x, y;
    cin >> x1 >> y1 >> x2 >> y2 >> x >> y;
    int64_t wide = abs(x1 - x2);
    int64_t high = abs(y1 - y2);
    bool isPossible = wide % x == 0 && high % y == 0 && (wide / x + high / y) % 2 == 0;
    cout << (isPossible ? "YES" : "NO") << '\n';
}
