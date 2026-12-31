#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    int64_t best = number - 1;

    for (int64_t other = 1; other < number; other++) {
        int64_t a = number;
        int64_t b = other;
        int64_t steps = 0;

        while (b > 0) {
            steps += a / b;
            a = exchange(b, a % b);
        }
        if (a == 1) {
            best = min(best, steps - 1);
        }
    }

    cout << best << '\n';
}
