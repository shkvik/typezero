#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    int64_t middle = size * (size - 1) / 2 + size;
    int64_t width = 2 * middle + 1;
    // The pairs of permutations by the difference of their inversions; the middle is no difference.
    vector<int64_t> pairs(width);
    pairs[middle] = 1 % modulo;
    int64_t answer = 0;

    for (int64_t length = 2; length <= size; length++) {
        int64_t reach = (length - 1) * (length - 2) / 2;
        int64_t most = length * (length - 1) / 2;
        int64_t above = 0;
        int64_t sum = 0;

        for (int64_t gap = reach; gap >= 1; gap--) {
            if (gap < length) {
                sum = (sum + (length - gap) * above) % modulo;
            }

            above = (above + pairs[middle + gap]) % modulo;
        }

        answer = (answer * length + sum) % modulo;
        vector<int64_t> first(width);
        vector<int64_t> second(width);
        int64_t window = 0;

        for (int64_t place = middle - reach; place <= middle + most; place++) {
            window = (window + pairs[place] - pairs[place - length] + modulo) % modulo;
            first[place] = window;
        }

        window = 0;

        for (int64_t place = middle + most; place >= middle - most; place--) {
            window = (window + first[place] - at(first, place + length) + modulo) % modulo;
            second[place] = window;
        }

        pairs = second;
    }

    cout << answer << '\n';
}
