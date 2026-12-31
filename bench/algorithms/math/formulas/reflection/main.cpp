#include "../../../shared/shared.hpp"

using namespace std;

int64_t weight(int64_t number) {
    int64_t unit = 1;

    while (unit <= number) {
        unit *= 10;
    }

    return number * (unit - 1 - number);
}

int main() {
    int64_t low, high;
    cin >> low >> high;
    int64_t best = max(weight(low), weight(high));

    for (int64_t unit = 10; unit <= 10'000'000'000; unit *= 10) {
        int64_t middle = unit / 2;

        if (middle >= low && middle <= high) {
            best = max(best, weight(middle));
        }
    }

    cout << best << '\n';
}
