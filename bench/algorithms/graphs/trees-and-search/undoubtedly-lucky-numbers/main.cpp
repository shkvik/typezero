#include "../../../shared/shared.hpp"

using namespace std;

// All the numbers up to the limit that are written with two digits.
void collect(set<int64_t>& lucky, int64_t limit, int64_t value, pair<int64_t, int64_t> digits) {
    if (value > limit) {
        return;
    }
    if (value != 0) {
        lucky.insert(value);
    }

    for (int64_t digit : {digits.first, digits.second}) {
        if (value != 0 || digit != 0) {
            collect(lucky, limit, value * 10 + digit, digits);
        }
    }
}

int main() {
    int64_t limit;
    cin >> limit;
    set<int64_t> lucky;

    for (int64_t first = 0; first <= 9; first++) {
        for (int64_t second = first + 1; second <= 9; second++) {
            collect(lucky, limit, 0, {first, second});
        }
    }

    cout << lucky.size() << '\n';
}
