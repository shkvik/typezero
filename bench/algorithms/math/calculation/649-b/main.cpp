#include "../../../shared/shared.hpp"

using namespace std;

int64_t climb(int64_t count) {
    return min(5 * count, count + 10);
}

int main() {
    int64_t porches, floors, flats, from, to;
    cin >> porches >> floors >> flats >> from >> to;
    int64_t first = (from - 1) / (floors * flats);
    int64_t second = (to - 1) / (floors * flats);
    int64_t low = (from - 1) / flats % floors;
    int64_t high = (to - 1) / flats % floors;

    if (first == second) {
        cout << climb(abs(low - high)) << '\n';
    } else {
        int64_t gap = abs(first - second);
        cout << climb(low) + 15 * min(gap, porches - gap) + climb(high) << '\n';
    }
}
