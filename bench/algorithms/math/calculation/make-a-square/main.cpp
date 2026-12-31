#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    cin >> digits;
    int64_t best = -1;

    for (int mask = 1; mask < 1 << digits.size(); mask++) {
        string taken;

        for (size_t index = 0; index < digits.size(); index++) {
            if ((mask >> index & 1) == 1) {
                taken += digits[index];
            }
        }

        int64_t value = stoll(taken);
        int64_t root = llround(sqrt(static_cast<double>(value)));
        int64_t removed = digits.size() - taken.size();

        if (taken[0] != '0' && root * root == value && (best < 0 || removed < best)) {
            best = removed;
        }
    }

    cout << best << '\n';
}
