#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    int64_t sum = 0;

    for (int64_t base = 2; base < number; base++) {
        for (int64_t rest = number; rest > 0; rest /= base) {
            sum += rest % base;
        }
    }

    int64_t divisor = gcd(sum, number - 2);
    cout << sum / divisor << '/' << (number - 2) / divisor << '\n';
}
