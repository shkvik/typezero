#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t money, number, price;
    cin >> money >> number >> price;
    int64_t left = money / price;
    int64_t length = 0;

    while (true) {
        int64_t digits = 0;
        int64_t following = 1;

        while (following <= number) {
            following *= 10;
            digits++;
        }

        int64_t count = min(following - number, left / digits);
        length += count;
        left -= count * digits;

        if (number + count < following) {
            break;
        }

        number = following;
    }

    cout << length << '\n';
}
