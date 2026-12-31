#include "../../../shared/shared.hpp"

using namespace std;

int64_t floorOf(int64_t value, int64_t divisor) {
    return value / divisor - (value % divisor < 0 ? 1 : 0);
}

int main() {
    int64_t divisor, from, to;
    cin >> divisor >> from >> to;
    cout << floorOf(to, divisor) - floorOf(from - 1, divisor) << '\n';
}
