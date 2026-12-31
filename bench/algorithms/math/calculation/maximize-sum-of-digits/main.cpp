#include "../../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        sum += rest % 10;
    }

    return sum;
}

int main() {
    int64_t number;
    cin >> number;
    int64_t best = number;

    for (int64_t unit = 10; unit <= number; unit *= 10) {
        int64_t other = number / unit * unit - 1;

        if (digitSum(other) > digitSum(best)) {
            best = other;
        }
        if (unit >= 1'000'000'000'000'000'000) {
            break;
        }
    }

    cout << best << '\n';
}
