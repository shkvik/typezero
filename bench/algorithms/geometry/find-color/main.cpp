#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y;
    cin >> x >> y;
    int64_t squared = x * x + y * y;
    int64_t radius = 0;

    while ((radius + 1) * (radius + 1) <= squared) {
        radius++;
    }

    bool isBlack = radius * radius == squared || (x * y > 0) == (radius % 2 == 0);
    cout << (isBlack ? "black" : "white") << '\n';
}
