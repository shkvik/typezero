#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    constexpr array<int64_t, 12> days = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
    int64_t month, weekday;
    cin >> month >> weekday;
    cout << (days[month - 1] + weekday - 1 + 6) / 7 << '\n';
}
