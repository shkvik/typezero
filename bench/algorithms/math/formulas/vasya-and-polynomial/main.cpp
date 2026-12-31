#include "../../../shared/shared.hpp"

using namespace std;

bool isSolved(int64_t point, int64_t value, int64_t twice) {
    if (value < 2 || twice < value) {
        return false;
    }

    int64_t sum = 0;
    int64_t scale = 1;
    bool isLarge = false;

    for (int64_t rest = twice; rest > 0; rest /= value) {
        int64_t digit = rest % value;

        if (digit > 0) {
            if (isLarge || digit > (value - sum) / scale) {
                return false;
            }

            sum += digit * scale;
        }
        if (isLarge || scale > value / point) {
            isLarge = true;
        } else {
            scale *= point;
        }
    }

    return sum == value;
}

bool isPower(int64_t value, int64_t twice) {
    if (value < 2) {
        return false;
    }

    int64_t rest = twice;
    int64_t count = 0;

    while (rest % value == 0) {
        rest /= value;
        count++;
    }

    return rest == 1 && count >= 2;
}

int main() {
    int64_t point, value, twice;
    cin >> point >> value >> twice;

    if (value == 1 && point == 1) {
        cout << (twice == 1 ? "inf" : "0") << '\n';

        return 0;
    }

    cout << (value == twice) + isSolved(point, value, twice) + (point == 1 && isPower(value, twice)) << '\n';
}
