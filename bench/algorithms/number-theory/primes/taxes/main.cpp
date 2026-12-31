#include <cstdint>

class Solution {
public:
    int64_t minTax(int64_t income) {
        auto isPrime = [](int64_t value) {
            for (int64_t divisor = 2; divisor * divisor <= value; divisor++) {
                if (value % divisor == 0) {
                    return false;
                }
            }

            return value > 1;
        };

        if (isPrime(income)) {
            return 1;
        }
        if (income % 2 == 0 || isPrime(income - 2)) {
            return 2;
        }

        return 3;
    }
};
