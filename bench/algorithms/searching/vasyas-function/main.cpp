#include "../../shared/shared.hpp"

using namespace std;

vector<int64_t> factors(int64_t value) {
    vector<int64_t> result;
    int64_t left = value;

    for (int64_t factor = 2; factor * factor <= left; factor++) {
        if (left % factor == 0) {
            result.push_back(factor);
        }

        while (left % factor == 0) {
            left /= factor;
        }
    }
    if (left > 1) {
        result.push_back(left);
    }

    return result;
}

int main() {
    int64_t x, y;
    cin >> x >> y;
    vector<int64_t> primes = factors(x);
    int64_t answer = 0;

    while (y > 0) {
        int64_t common = gcd(x, y);
        x /= common;
        y /= common;
        int64_t step = y;

        for (int64_t prime : primes) {
            if (x % prime == 0) {
                step = min(step, y % prime);
            }
        }

        answer += step;
        y -= step;
    }

    cout << answer << '\n';
}
