#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    constexpr array<int64_t, 16> holes = {1, 0, 0, 0, 1, 0, 1, 0, 2, 1, 1, 2, 0, 1, 0, 0};
    int64_t value;
    cin >> value;
    int64_t sum = 0;

    do {
        sum += holes[value % 16];
        value /= 16;
    } while (value > 0);
    cout << sum << '\n';
}
