#include "../../../shared/shared.hpp"

using namespace std;

int64_t solve(int64_t length, int64_t low, int64_t high) {
    int64_t width = high - low + 1;

    if (length <= 2) {
        return length == 1 ? width : width * (width - 1);
    }
    if (length > 24) {
        return 0;
    }

    vector<int64_t> powers = {0};

    for (int64_t base = 1;; base++) {
        int64_t own = 1;

        for (int64_t index = 1; index < length && own <= high; index++) {
            own *= base;
        }
        if (own > high) {
            break;
        }

        powers.push_back(own);
    }

    int64_t total = 0;

    for (size_t p = 1; p < powers.size(); p++) {
        for (size_t q = 1; q < p; q++) {
            if (gcd(p, q) == 1) {
                total += max<int64_t>(0, high / powers[p] - (low + powers[q] - 1) / powers[q] + 1);
            }
        }
    }

    return 2 * total;
}

int main() {
    int64_t length, low, high;
    cin >> length >> low >> high;
    cout << solve(length, low, high) << '\n';
}
