#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    int64_t most = a * b * c;
    vector<int64_t> divisors(most + 1);

    for (int64_t divisor = 1; divisor <= most; divisor++) {
        for (int64_t number = divisor; number <= most; number += divisor) {
            divisors[number]++;
        }
    }

    int64_t sum = 0;

    for (int64_t i = 1; i <= a; i++) {
        for (int64_t j = 1; j <= b; j++) {
            for (int64_t k = 1; k <= c; k++) {
                sum += divisors[i * j * k];
            }
        }
    }

    cout << sum % (1 << 30) << '\n';
}
