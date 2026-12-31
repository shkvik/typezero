#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t value;
    cin >> value;
    int64_t divisors = 0;

    for (int64_t divisor = 1; divisor * divisor <= value; divisor++) {
        if (value % divisor == 0) {
            divisors += divisor * divisor == value ? 1 : 2;
        }
    }

    cout << divisors << '\n';
}
