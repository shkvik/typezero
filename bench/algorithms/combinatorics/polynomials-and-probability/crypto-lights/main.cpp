#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    Factorials factorials(100'000, modulo);
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t lights, gap;
        cin >> lights >> gap;
        int64_t expected = 1;

        for (int64_t lit = 1; lights - (lit - 1) * (gap - 1) >= lit; lit++) {
            int64_t good = factorials.choose(lights - (lit - 1) * (gap - 1), lit);
            expected = (expected + good * power(factorials.choose(lights, lit), modulo - 2, modulo)) % modulo;
        }

        cout << expected << '\n';
    }
}
