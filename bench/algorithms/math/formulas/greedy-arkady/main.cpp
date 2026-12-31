#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t candies, people, most, limit;
    cin >> candies >> people >> most >> limit;
    int64_t best = 0;

    for (int64_t times = 1; times <= limit && times - 1 <= (candies - 1) / people; times++) {
        int64_t parts = people * (times - 1) + 1;
        int64_t size = min(most, candies / parts);

        if (size > 0 && (candies / size + people - 1) / people == times) {
            best = max(best, size * times);
        }
    }

    cout << best << '\n';
}
