#include "../../../shared/shared.hpp"

using namespace std;

int64_t smallestWith(int64_t left) {
    int64_t number = 0;
    int64_t unit = 1;

    for (int64_t digit = 9; digit > 0; digit--) {
        int64_t taken = min(digit, left);
        number += taken * unit;
        left -= taken;
        unit *= 10;

        if (left == 0) {
            return number;
        }
    }

    return -1;
}

int main() {
    int64_t tests;
    cin >> tests;

    for (int64_t sum : readInts(tests)) {
        cout << smallestWith(sum) << '\n';
    }
}
