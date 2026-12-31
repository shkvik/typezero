#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t low, high;
        cin >> low >> high;
        int64_t size = high - low + 1;
        vector<int64_t> divisors(high + 1);
        int64_t bad = 0;

        for (int64_t divisor = low; divisor <= high; divisor++) {
            for (int64_t number = 2 * divisor; number <= high; number += divisor) {
                bad += divisors[number];
                divisors[number]++;
            }
        }

        bad += max<int64_t>(0, high / 6 - (low + 2) / 3 + 1);
        bad += max<int64_t>(0, high / 15 - (low + 5) / 6 + 1);
        cout << size * (size - 1) * (size - 2) / 6 - bad << '\n';
    }
}
