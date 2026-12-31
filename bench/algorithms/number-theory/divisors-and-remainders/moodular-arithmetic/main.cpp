#include "../../../shared/shared.hpp"

using namespace std;

// How many values of the function can be chosen freely.
int64_t cycles(int64_t prime, int64_t factor) {
    if (factor <= 1) {
        return prime - 1 + factor;
    }

    int64_t length = 1;

    for (int64_t value = factor; value != 1; value = value * factor % prime) {
        length++;
    }

    return (prime - 1) / length;
}

int main() {
    int64_t prime, factor;
    cin >> prime >> factor;
    cout << power(prime, cycles(prime, factor), 1'000'000'007) << '\n';
}
