#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t limit = 1'300'000;

bool isPalindrome(int64_t value) {
    int64_t backwards = 0;

    for (int64_t left = value; left > 0; left /= 10) {
        backwards = backwards * 10 + left % 10;
    }

    return backwards == value;
}

int main() {
    int64_t top, bottom;
    cin >> top >> bottom;
    vector<bool> isComposite(limit);
    int64_t primes = 0;
    int64_t palindromes = 0;
    int64_t best = 0;

    for (int64_t value = 1; value < limit; value++) {
        if (value > 1 && !isComposite[value]) {
            primes++;

            for (int64_t place = value * value; place < limit; place += value) {
                isComposite[place] = true;
            }
        }

        palindromes += isPalindrome(value) ? 1 : 0;

        if (primes * bottom <= top * palindromes) {
            best = value;
        }
    }

    cout << best << '\n';
}
