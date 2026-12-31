#include "../../../shared/shared.hpp"

using namespace std;

constexpr array<int64_t, 14> lucky = {4, 7, 44, 47, 74, 77, 444, 447, 474, 477, 744, 747, 774, 777};

int main() {
    int64_t number;
    cin >> number;
    cout << (ranges::any_of(lucky, [&](int64_t own) { return number % own == 0; }) ? "YES" : "NO") << '\n';
}
