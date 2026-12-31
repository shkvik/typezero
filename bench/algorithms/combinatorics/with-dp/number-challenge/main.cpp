#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1 << 30;
constexpr int64_t size_ = 2001;

int64_t mobius(int64_t value) {
    int64_t sign = 1;

    for (int64_t prime = 2; prime * prime <= value; prime++) {
        if (value % prime != 0) {
            continue;
        }

        value /= prime;
        sign = -sign;

        if (value % prime == 0) {
            return 0;
        }
    }

    return value > 1 ? -sign : sign;
}

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    int64_t total = 0;

    for (int64_t first = 1; first <= a; first++) {
        array<bool, size_> isCoprime;

        for (int64_t other = 0; other < size_; other++) {
            isCoprime[other] = gcd(first, other) == 1;
        }

        auto inner = [&](int64_t limit) {
            int64_t sum = 0;

            for (int64_t index = 1; index <= limit; index++) {
                sum += isCoprime[index] ? limit / index : 0;
            }

            return sum;
        };

        int64_t sum = 0;

        for (int64_t divisor = 1; divisor <= min(b, c); divisor++) {
            int64_t sign = mobius(divisor);

            if (sign != 0 && isCoprime[divisor]) {
                sum += sign * inner(b / divisor) * inner(c / divisor);
            }
        }

        total = (total + a / first * (sum % modulo)) % modulo;
    }

    cout << total << '\n';
}
