#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t one, other;
    cin >> one >> other;
    int64_t base = 2;

    for (char digit : to_string(one) + to_string(other)) {
        base = max<int64_t>(base, digit - '0' + 1);
    }

    int64_t length = 0;
    int64_t carry = 0;

    while (one > 0 || other > 0 || carry > 0) {
        int64_t sum = one % 10 + other % 10 + carry;
        carry = sum >= base ? 1 : 0;
        one /= 10;
        other /= 10;
        length++;
    }

    cout << length << '\n';
}
