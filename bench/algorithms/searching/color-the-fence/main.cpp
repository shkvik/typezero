#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    vector<int64_t> prices = readInts(9);
    int64_t least = ranges::min(prices);
    string digits;

    for (int64_t length = left / least; length > 0; length--) {
        int digit = 8;

        while (left - prices[digit] < (length - 1) * least) {
            digit--;
        }

        digits += '1' + digit;
        left -= prices[digit];
    }

    cout << (digits.empty() ? "-1" : digits) << '\n';
}
