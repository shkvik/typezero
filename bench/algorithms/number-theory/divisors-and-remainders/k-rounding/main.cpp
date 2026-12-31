#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number, zeroes;
    cin >> number >> zeroes;
    int64_t unit = 1;

    while (zeroes-- > 0) {
        unit *= 10;
    }

    cout << lcm(number, unit) << '\n';
}
