#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count, modulo;
    cin >> count >> modulo;
    int64_t sum = 0;

    for (int64_t half = 1; half <= count; half++) {
        int64_t value = half;

        for (int64_t left = half; left > 0; left /= 10) {
            value = value * 10 + left % 10;
        }

        sum += value;
    }

    cout << sum % modulo << '\n';
}
