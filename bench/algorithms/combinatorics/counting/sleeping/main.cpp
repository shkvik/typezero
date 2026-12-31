#include "../../../shared/shared.hpp"

using namespace std;

// How many digits are not noughts.
int64_t filled(int64_t value) {
    return ranges::count_if(to_string(value), [](char digit) { return digit != '0'; });
}

// How many times at least so many digits change on the way from nought to a number.
int64_t changes(int64_t last, int64_t needed) {
    int64_t unit = 1;

    for (int64_t step = 1; step < needed; step++) {
        unit *= 10;

        if (unit > last) {
            return 0;
        }
    }

    return last / unit;
}

int main() {
    int64_t hours, minutes, digits, h1, m1, h2, m2;
    cin >> hours >> minutes >> digits >> h1 >> m1 >> h2 >> m2;
    int64_t turned = filled(minutes - 1);
    auto seen = [&](int64_t hour, int64_t minute) {
        return hour * changes(minutes - 1, digits) + changes(minute, digits) + changes(hour, digits - turned);
    };

    int64_t result = seen(h2, m2) - seen(h1, m1);

    if (pair(h2, m2) < pair(h1, m1)) {
        result += seen(hours - 1, minutes - 1) + (filled(hours - 1) + turned >= digits ? 1 : 0);
    }

    cout << result << '\n';
}
