#include "../../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (; value > 0; value /= 10) {
        sum += value % 10;
    }

    return sum;
}

int main() {
    int64_t left;
    cin >> left;
    int64_t number = 0;

    while (left > 0) {
        number++;

        if (digitSum(number) == 10) {
            left--;
        }
    }

    cout << number << '\n';
}
