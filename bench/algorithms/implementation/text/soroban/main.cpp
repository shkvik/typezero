#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;

    do {
        int64_t digit = number % 10;
        cout << (digit >= 5 ? "-O" : "O-") << '|' << string(digit % 5, 'O') << '-'
             << string(4 - digit % 5, 'O') << '\n';
        number /= 10;
    } while (number > 0);
}
