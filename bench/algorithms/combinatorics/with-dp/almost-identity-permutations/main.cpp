#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, most;
    cin >> size >> most;
    constexpr array<int64_t, 5> moved = {1, 0, 1, 2, 9};
    int64_t total = 0;
    int64_t ways = 1;

    for (int64_t own = 0; own <= most; own++) {
        total += ways * moved[own];
        ways = ways * (size - own) / (own + 1);
    }

    cout << total << '\n';
}
