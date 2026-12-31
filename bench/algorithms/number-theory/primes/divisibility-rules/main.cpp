#include "../../../shared/shared.hpp"

using namespace std;

// How many last digits tell if a number is divisible; 0 if any count is not enough.
int64_t digitsFor(int64_t base, int64_t part) {
    int64_t rest = 1;

    for (int64_t count = 1; count <= 10; count++) {
        rest = rest * base % part;

        if (rest == 0) {
            return count;
        }
    }

    return 0;
}

string typeOf(int64_t base, int64_t part) {
    if (digitsFor(base, part) > 0) {
        return "2-type";
    }
    if ((base - 1) % part == 0) {
        return "3-type";
    }

    return (base + 1) % part == 0 ? "11-type" : "7-type";
}

bool isMixed(int64_t base, int64_t divisor) {
    int64_t rest = divisor;

    for (int64_t factor = 2; factor <= divisor; factor++) {
        int64_t part = 1;

        while (rest % factor == 0) {
            rest /= factor;
            part *= factor;
        }
        if (part > 1 && typeOf(base, part) == "7-type") {
            return false;
        }
    }

    return true;
}

int main() {
    int64_t base, divisor;
    cin >> base >> divisor;
    string kind = typeOf(base, divisor);

    if (kind == "7-type" && isMixed(base, divisor)) {
        kind = "6-type";
    }

    cout << kind << '\n';

    if (kind == "2-type") {
        cout << digitsFor(base, divisor) << '\n';
    }
}
