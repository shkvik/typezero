#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sum;
    cin >> sum;
    int64_t over = (sum - 1) / 2;

    while (gcd(over, sum - over) != 1) {
        over--;
    }

    cout << over << ' ' << sum - over << '\n';
}
