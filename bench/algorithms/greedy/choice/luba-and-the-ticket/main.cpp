#include "../../../shared/shared.hpp"

using namespace std;

array<int64_t, 28> cheapest(const string& digits) {
    array<int64_t, 28> best;
    best.fill(3);

    for (int number = 0; number < 1000; number++) {
        array<int, 3> chosen = {number / 100, number / 10 % 10, number % 10};
        int64_t changes = 0;

        for (int index = 0; index < 3; index++) {
            changes += chosen[index] != digits[index] - '0' ? 1 : 0;
        }

        int64_t& own = best[chosen[0] + chosen[1] + chosen[2]];
        own = min(own, changes);
    }

    return best;
}

int main() {
    string digits;
    cin >> digits;
    array<int64_t, 28> left = cheapest(digits.substr(0, 3));
    array<int64_t, 28> right = cheapest(digits.substr(3));
    int64_t best = 6;

    for (int sum = 0; sum < 28; sum++) {
        best = min(best, left[sum] + right[sum]);
    }

    cout << best << '\n';
}
