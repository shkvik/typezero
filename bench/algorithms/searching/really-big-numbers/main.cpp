#include "../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        sum += rest % 10;
    }

    return sum;
}

int main() {
    int64_t most, difference;
    cin >> most >> difference;
    int64_t low = 0;
    int64_t high = most + 1;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (middle - digitSum(middle) >= difference ? high : low) = middle;
    }

    cout << most - high + 1 << '\n';
}
