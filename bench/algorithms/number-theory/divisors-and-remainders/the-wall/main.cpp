#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y, from, to;
    cin >> x >> y >> from >> to;
    int64_t step = lcm(x, y);
    cout << to / step - (from - 1) / step << '\n';
}
