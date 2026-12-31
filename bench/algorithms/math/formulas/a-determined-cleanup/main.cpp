#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, base;
    cin >> left >> base;
    vector<int64_t> digits;

    while (left != 0) {
        int64_t digit = (left % base + base) % base;
        digits.push_back(digit);
        left = -(left - digit) / base;
    }

    cout << digits.size() << '\n';

    for (int64_t digit : digits) {
        cout << digit << ' ';
    }
}
