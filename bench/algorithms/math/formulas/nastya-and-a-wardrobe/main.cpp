#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t dresses, months;
    cin >> dresses >> months;

    if (dresses == 0) {
        cout << 0 << '\n';

        return 0;
    }

    int64_t start = (2 * (dresses % modulo) - 1 + modulo) % modulo;
    cout << (start * power(2, months, modulo) + 1) % modulo << '\n';
}
