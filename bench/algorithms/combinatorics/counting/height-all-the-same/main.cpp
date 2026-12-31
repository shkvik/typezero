#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t rows, columns, low, high;
    cin >> rows >> columns >> low >> high;
    int64_t heights = high - low + 1;
    int64_t ways = power(heights, rows * columns, modulo);

    if (rows * columns % 2 == 0) {
        ways = (ways + heights % 2) * ((modulo + 1) / 2) % modulo;
    }

    cout << ways << '\n';
}
