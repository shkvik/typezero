#include "../../../shared/shared.hpp"

using namespace std;

int64_t digitSum(int64_t value) {
    int64_t sum = 0;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        sum += rest % 10;
    }

    return sum;
}

bool isSmith(int64_t value) {
    int64_t rest = value;
    int64_t sum = 0;

    for (int64_t factor = 2; factor * factor <= rest; factor++) {
        while (rest % factor == 0) {
            rest /= factor;
            sum += digitSum(factor);
        }
    }
    if (rest == value) {
        return false;
    }

    return sum + (rest > 1 ? digitSum(rest) : 0) == digitSum(value);
}

int main() {
    int64_t wanted;
    cin >> wanted;
    int64_t number = 1;

    for (int64_t found = 0; found < wanted;) {
        number++;

        if (isSmith(number)) {
            found++;
        }
    }

    cout << number << '\n';
}
