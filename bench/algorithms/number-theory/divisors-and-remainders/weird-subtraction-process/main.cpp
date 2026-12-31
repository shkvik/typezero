#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b;
    cin >> a >> b;

    while (a > 0 && b > 0 && (a >= 2 * b || b >= 2 * a)) {
        if (a >= 2 * b) {
            a %= 2 * b;
        } else {
            b %= 2 * a;
        }
    }

    cout << a << ' ' << b << '\n';
}
