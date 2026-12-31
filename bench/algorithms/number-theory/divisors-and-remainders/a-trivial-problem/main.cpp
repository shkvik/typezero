#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t wanted;
    cin >> wanted;
    int64_t zeros = 0;
    int64_t number = 0;

    while (zeros < wanted) {
        number += 5;

        for (int64_t left = number; left % 5 == 0; left /= 5) {
            zeros++;
        }
    }
    if (zeros != wanted) {
        cout << "0\n";

        return 0;
    }

    cout << "5\n";

    for (int64_t shift = 0; shift < 5; shift++) {
        cout << number + shift << ' ';
    }
}
