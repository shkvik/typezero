#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t years;
    cin >> years;

    if (years == 0) {
        cout << 1 << '\n';

        return 0;
    }

    int64_t half = power(2, years - 1, modulo);
    cout << half * ((2 * half + 1) % modulo) % modulo << '\n';
}
