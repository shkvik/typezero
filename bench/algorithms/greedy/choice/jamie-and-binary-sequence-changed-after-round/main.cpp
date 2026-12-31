#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sum, extra;
    cin >> sum >> extra;
    map<int64_t, int64_t> counts;
    int64_t top = 0;

    for (int64_t bit = 0; bit < 62; bit++) {
        if ((sum >> bit & 1) == 1) {
            counts[bit] = 1;
            extra--;
            top = bit;
        }
    }
    if (extra < 0) {
        cout << "No\n";

        return 0;
    }

    while (counts[top] <= extra) {
        extra -= counts[top];
        counts[top - 1] += 2 * counts[top];
        counts[top] = 0;
        top--;
    }

    vector<int64_t> powers;

    for (int64_t bit = top; bit >= min<int64_t>(top, 0) - 1; bit--) {
        powers.insert(powers.end(), counts[bit], bit);
    }

    int64_t last = powers.back();
    powers.pop_back();

    for (; extra > 0; extra--) {
        last--;
        powers.push_back(last);
    }

    powers.push_back(last);
    cout << "Yes\n";

    for (int64_t own : powers) {
        cout << own << ' ';
    }
}
