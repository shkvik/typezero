#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    int64_t best = a + b + c;

    for (auto [x, y] : {pair(a, b), pair(b, c), pair(a, c)}) {
        if (x % 2 == y % 2) {
            best = min(best, max(x, y));
        }
    }

    cout << best << '\n';
}
