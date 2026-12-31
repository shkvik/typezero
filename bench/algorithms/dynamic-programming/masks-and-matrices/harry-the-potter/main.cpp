#include "../../../shared/shared.hpp"

using namespace std;

// The sorted sums of the parts of each set.
vector<vector<int64_t>> sumsOfParts(const vector<int64_t>& list) {
    vector<vector<int64_t>> all = {{0}};

    for (size_t mask = 1; mask < size_t(1) << list.size(); mask++) {
        int64_t own = list[countr_zero(mask)];
        const vector<int64_t>& before = all[mask & (mask - 1)];
        vector<int64_t> moved;

        for (int64_t sum : before) {
            moved.push_back(sum + own);
        }

        vector<int64_t> merged;
        ranges::merge(before, moved, back_inserter(merged));
        all.push_back(merged);
    }

    return all;
}

// If a set can be cleared with one step less than it has numbers: two of its parts have to be near enough.
bool isGood(const vector<int64_t>& numbers, size_t mask, const vector<int64_t>& first,
            const vector<int64_t>& second) {
    int64_t sum = 0;
    int64_t members = popcount(mask);

    for (size_t index = 0; index < numbers.size(); index++) {
        sum += (mask >> index & 1) == 1 ? numbers[index] : 0;
    }
    if ((abs(sum) + members) % 2 == 0) {
        return false;
    }

    size_t needed = abs(sum) < members ? 3 : 1;
    size_t above = second.size();
    size_t below = second.size();
    size_t found = 0;

    for (int64_t one : first) {
        while (above > 0 && 2 * (one + second[above - 1]) >= sum + members) {
            above--;
        }

        while (below > 0 && 2 * (one + second[below - 1]) > sum - members) {
            below--;
        }

        found += above - below;

        if (found >= needed) {
            return true;
        }
    }

    return false;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    erase(numbers, 0);
    size_t half = numbers.size() / 2;
    vector<vector<int64_t>> low = sumsOfParts({numbers.begin(), numbers.begin() + half});
    vector<vector<int64_t>> high = sumsOfParts({numbers.begin() + half, numbers.end()});
    size_t all = (size_t(1) << numbers.size()) - 1;
    vector<int64_t> groups(all + 1);

    for (size_t mask = 1; mask <= all; mask++) {
        if (groups[mask] > 0 || !isGood(numbers, mask, low[mask & ((1 << half) - 1)], high[mask >> half])) {
            continue;
        }

        size_t rest = all ^ mask;

        for (size_t part = rest;; part = (part - 1) & rest) {
            groups[part | mask] = max(groups[part | mask], groups[part] + 1);

            if (part == 0) {
                break;
            }
        }
    }

    cout << int64_t(numbers.size()) - groups[all] << '\n';
}
