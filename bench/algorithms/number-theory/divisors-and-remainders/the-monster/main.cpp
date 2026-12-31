#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;

    for (int step = 0; step < 1000 && b != d; step++) {
        if (b < d) {
            b += a;
        } else {
            d += c;
        }
    }

    cout << (b == d ? b : -1) << '\n';
}
