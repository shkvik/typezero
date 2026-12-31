#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t innerModulo = 998'244'353;
constexpr int64_t outerModulo = 1'000'000'007;
constexpr int64_t block = 1'000'000;

int64_t closeTo(int64_t value) {
    return (value % innerModulo + innerModulo) % innerModulo;
}

// Numbers of one length: how many digits the longest numbers that stand before them have.
struct Range {
    vector<int64_t> tens;
    int64_t length;
    int64_t most;
    int64_t base;

    // The place in the order of texts without the value, up to a constant.
    int64_t slope(int64_t value) const {
        int64_t sum = -value;
        int64_t rest = value;

        for (int64_t index = 0; index < length; index++) {
            sum += rest;
            rest /= 10;
        }

        for (int64_t other = length + 1; other <= most; other++) {
            sum += value * tens[other - length];
        }

        return sum;
    }

    int64_t direct(int64_t from, int64_t to) const {
        int64_t sum = 0;

        for (int64_t value = from; value <= to; value++) {
            sum += closeTo(slope(value) + base);
        }

        return sum % outerModulo;
    }

    int64_t sum(int64_t from, int64_t to) const {
        int64_t first = (from + block - 1) / block;
        int64_t last = (to + 1) / block;

        if (first >= last) {
            return direct(from, to);
        }

        vector<int64_t> list;

        for (int64_t value = 0; value < block; value++) {
            list.push_back(closeTo(slope(value)));
        }

        sort(list.begin(), list.end());
        int64_t all = sumOf(list) % outerModulo;
        int64_t total = direct(from, first * block - 1) + direct(last * block, to);

        for (int64_t index = first; index < last; index++) {
            int64_t own = closeTo(slope(index * block) + base);
            int64_t over = list.end() - lower_bound(list.begin(), list.end(), innerModulo - own);
            total = (total + own * block + all - over * innerModulo % outerModulo) % outerModulo;
        }

        return total;
    }
};

int main() {
    int64_t last;
    cin >> last;
    int64_t digits = ssize(to_string(last));
    vector<int64_t> tens = {1};

    for (int64_t index = 0; index < 13; index++) {
        tens.push_back(tens[index] * 10);
    }

    int64_t ones = accumulate(tens.begin(), tens.begin() + digits, int64_t(0));
    int64_t total = 0;

    for (int64_t length = 1; length <= digits; length++) {
        int64_t from = tens[length - 1];
        int64_t to = min(last, tens[length] - 1);
        int64_t base = length - ones;
        Range low{tens, length, digits, base};

        if (length == digits) {
            total += low.sum(from, to);
            continue;
        }

        int64_t middle = (last + 1) / tens[digits - length];
        Range high{tens, length, digits - 1, base + last + 1};
        total += low.sum(from, min(to, middle)) + high.sum(max(from, middle + 1), to);
    }

    cout << (total % outerModulo + outerModulo) % outerModulo << '\n';
}
