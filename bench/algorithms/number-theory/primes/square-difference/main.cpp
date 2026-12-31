#include "../../../shared/shared.hpp"

using namespace std;

bool isPrime(int64_t value) {
    for (int64_t factor = 2; factor * factor <= value; factor++) {
        if (value % factor == 0) {
            return false;
        }
    }

    return true;
}

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t a, b;
        cin >> a >> b;
        cout << (a - b == 1 && isPrime(a + b) ? "YES" : "NO") << '\n';
    }
}
