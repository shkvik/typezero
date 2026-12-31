#include <cstdint>

class Solution {
public:
    int64_t countArrays(int64_t length, int64_t wanted, int64_t bits, int64_t modulo) {
        struct Matrix {
            int64_t a, b, c, d;
        };

        auto multiply = [&](Matrix first, Matrix second) {
            return Matrix{
                (first.a * second.a + first.b * second.c) % modulo,
                (first.a * second.b + first.b * second.d) % modulo,
                (first.c * second.a + first.d * second.c) % modulo,
                (first.c * second.b + first.d * second.d) % modulo,
            };
        };

        auto power = [&](Matrix base) {
            Matrix result = {1, 0, 0, 1};
            Matrix square = base;

            for (int64_t left = length; left > 0; left /= 2) {
                if (left % 2 == 1) {
                    result = multiply(result, square);
                }

                square = multiply(square, square);
            }

            return result;
        };

        Matrix pairs = power({1, 1, 1, 0});
        Matrix doubled = power({2, 0, 0, 1});
        int64_t zeros = (pairs.a + pairs.b) % modulo;
        int64_t ones = (doubled.a - zeros + modulo) % modulo;
        int64_t left = wanted;
        int64_t result = 1 % modulo;

        for (int64_t bit = 0; bit < bits; bit++) {
            result = result * (left % 2 == 1 ? ones : zeros) % modulo;
            left /= 2;
        }

        return left > 0 ? 0 : result;
    }
};
