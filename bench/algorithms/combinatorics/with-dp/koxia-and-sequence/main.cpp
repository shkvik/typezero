#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, sum, whole;
    cin >> size >> sum >> whole;
    int64_t answer = 0;

    for (int bit = 0; bit < 20; bit++) {
        int64_t own = 1 << bit;

        if (size % 2 == 0 || (whole & own) == 0 || sum < own) {
            continue;
        }

        int64_t rest = whole ^ own;
        int64_t taken = sum - own;
        // All the parts of the other bits: the choice is odd if the bits of one number are inside the other.
        for (int64_t part = rest;; part = (part - 1) & rest) {
            if ((taken & ~(size * (part | own) - own)) == 0) {
                answer ^= own;
            }
            if (part == 0) {
                break;
            }
        }
    }

    cout << answer << '\n';
}
