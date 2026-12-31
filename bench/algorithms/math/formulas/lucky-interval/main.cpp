#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1'000'000'000'000'000;
map<pair<int64_t, int64_t>, int64_t> known;

int64_t luckyDigit(int64_t digit) {
    return digit == 4 || digit == 7 ? 1 : 0;
}

int64_t lucky(int64_t value) {
    int64_t count = 0;

    for (int64_t rest = value; rest > 0; rest /= 10) {
        count += luckyDigit(rest % 10);
    }

    return count;
}

int64_t shortened(int64_t least, int64_t digit) {
    return digit >= least % 10 ? least / 10 : least / 10 + 1;
}

int64_t single(int64_t least, int64_t count) {
    if (count < 0) {
        return far;
    }
    if (least <= 9) {
        int64_t value = least;

        if (count >= 2) {
            value = 0;

            for (int64_t index = 0; index < count; index++) {
                value = value * 10 + 4;
            }
        }

        while (lucky(value) != count) {
            value++;
        }

        return value;
    }
    if (auto ready = known.find({least, count}); ready != known.end()) {
        return ready->second;
    }

    int64_t best = far;

    for (int64_t digit = 0; digit < 10; digit++) {
        int64_t head = single(shortened(least, digit), count - luckyDigit(digit));

        if (head < far) {
            best = min(best, head * 10 + digit);
        }
    }

    return known[{least, count}] = best;
}

vector<int64_t> headsOf(const vector<int64_t>& counts, int64_t digit) {
    vector<int64_t> heads;

    for (size_t index = 0; index < counts.size(); index++) {
        int64_t place = digit + index;
        int64_t head = counts[index] - luckyDigit(place % 10);

        if (place / 10 == ssize(heads)) {
            heads.push_back(head);
        }
        if (head < 0 || heads[place / 10] != head) {
            return {};
        }
    }

    return heads;
}

int64_t smallest(const vector<int64_t>& counts, int64_t least, int64_t depth) {
    if (counts.size() == 1) {
        return single(least, counts[0]);
    }
    if (depth > 13) {
        return far;
    }

    int64_t best = far;

    for (int64_t digit = 0; digit < 10; digit++) {
        vector<int64_t> heads = headsOf(counts, digit);

        if (heads.empty()) {
            continue;
        }

        int64_t head = smallest(heads, shortened(least, digit), depth + 1);

        if (head < far) {
            best = min(best, head * 10 + digit);
        }
    }

    return best;
}

int64_t interval(int64_t start, int64_t length) {
    if (length >= 1000) {
        int64_t head = start / 10;
        int64_t last = (start + length - 1) / 10;

        return interval(head, last - head + 1) * 10 + start % 10;
    }

    vector<int64_t> counts;

    for (int64_t index = 0; index < length; index++) {
        counts.push_back(lucky(start + index));
    }

    return smallest(counts, start + 1, 0);
}

int main() {
    int64_t start, length;
    cin >> start >> length;
    cout << interval(start, length) << '\n';
}
