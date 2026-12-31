#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t most, a, b, c, d;
    cin >> most >> a >> b >> c >> d;
    auto isFine = [&](int64_t value) {
        return value >= 1 && value <= most;
    };

    int64_t corners = 0;

    for (int64_t corner = 1; corner <= most; corner++) {
        corners += isFine(corner + b - c) && isFine(corner + a - d) && isFine(corner + a + b - c - d) ? 1 : 0;
    }

    cout << corners * most << '\n';
}
