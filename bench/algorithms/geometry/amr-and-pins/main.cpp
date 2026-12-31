#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t radius, x1, y1, x2, y2;
    cin >> radius >> x1 >> y1 >> x2 >> y2;
    int64_t squared = (x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2);
    int64_t steps = 0;

    while (4 * radius * radius * steps * steps < squared) {
        steps++;
    }

    cout << steps << '\n';
}
