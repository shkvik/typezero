#include "../../../shared/shared.hpp"

using namespace std;

// Fish, rabbit and chicken by their number.
constexpr array<int, 7> week = {0, 1, 2, 0, 2, 1, 0};

int64_t daysFrom(int64_t start, array<int64_t, 3> left) {
    for (int64_t days = 0;; days++) {
        int food = week[(start + days) % 7];

        if (left[food] == 0) {
            return days;
        }

        left[food]--;
    }
}

int main() {
    int64_t fish, rabbit, chicken;
    cin >> fish >> rabbit >> chicken;
    int64_t weeks = min({fish / 3, rabbit / 2, chicken / 2});
    int64_t days = 0;

    for (int64_t start = 0; start < 7; start++) {
        days = max(days, daysFrom(start, {fish - 3 * weeks, rabbit - 2 * weeks, chicken - 2 * weeks}));
    }

    cout << 7 * weeks + days << '\n';
}
