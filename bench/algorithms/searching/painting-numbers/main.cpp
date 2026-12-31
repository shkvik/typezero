#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> gains(size);

    for (int64_t divisor = 1; divisor <= size; divisor++) {
        gains[divisor - 1] -= size / divisor;

        for (int64_t number = divisor; number <= size; number += divisor) {
            gains[number - 1]++;
        }
    }

    sort(gains.rbegin(), gains.rend());
    int64_t sum = 0;

    for (int64_t gain : gains) {
        sum += gain;
        cout << sum << ' ';
    }
}
