#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t from, to, divisor, multiple;
    cin >> from >> to >> divisor >> multiple;
    int64_t product = multiple % divisor == 0 ? multiple / divisor : 0;
    int64_t pairs = 0;

    for (int64_t a = 1; a * a <= product; a++) {
        int64_t b = product / a;

        if (product % a == 0 && a * divisor >= from && b * divisor <= to && gcd(a, b) == 1) {
            pairs += a == b ? 1 : 2;
        }
    }

    cout << pairs << '\n';
}
