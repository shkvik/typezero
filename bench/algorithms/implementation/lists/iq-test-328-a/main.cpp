#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;

    if (b - a == c - b && c - b == d - c) {
        cout << 2 * d - c << '\n';

        return 0;
    }

    bool isGeometric = b * b == a * c && c * c == b * d;
    cout << (isGeometric && d * d % c == 0 ? d * d / c : 42) << '\n';
}
