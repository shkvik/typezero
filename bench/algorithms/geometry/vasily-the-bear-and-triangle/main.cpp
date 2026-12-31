#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y;
    cin >> x >> y;
    int64_t side = abs(x) + abs(y);
    int64_t high = y > 0 ? side : -side;

    if (x > 0) {
        cout << "0 " << high << ' ' << side << " 0\n";
    } else {
        cout << -side << " 0 0 " << high << '\n';
    }
}
