#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string digits;
    cin >> size >> digits;
    sort(digits.begin(), digits.begin() + size);
    sort(digits.begin() + size, digits.end());
    bool isLess = true;
    bool isMore = true;

    for (int64_t index = 0; index < size; index++) {
        isLess &= digits[index] < digits[size + index];
        isMore &= digits[index] > digits[size + index];
    }

    cout << (isLess || isMore ? "YES" : "NO") << '\n';
}
