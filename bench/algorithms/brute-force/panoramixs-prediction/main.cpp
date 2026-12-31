#include "../../shared/shared.hpp"

using namespace std;

bool isPrime(int64_t value) {
    for (int64_t divisor = 2; divisor * divisor <= value; divisor++) {
        if (value % divisor == 0) {
            return false;
        }
    }

    return value > 1;
}

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t following = first + 1;

    while (!isPrime(following)) {
        following++;
    }

    cout << (following == second ? "YES" : "NO") << '\n';
}
