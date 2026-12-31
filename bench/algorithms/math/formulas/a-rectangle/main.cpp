#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x1, y1, x2, y2;
    cin >> x1 >> y1 >> x2 >> y2;
    int64_t wide = (x2 - x1) / 2;
    int64_t high = (y2 - y1) / 2;
    cout << (wide + 1) * (high + 1) + wide * high << '\n';
}
