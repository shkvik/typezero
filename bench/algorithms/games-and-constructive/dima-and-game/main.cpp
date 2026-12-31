#include "../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The gaps up to an end that have one Grundy number.
struct Gaps {
    int64_t from;
    int64_t to;
    int nimber;
};

int main() {
    int64_t pairs, limit;
    cin >> pairs >> limit;
    vector<Gaps> all = {{1, 2, 0}};
    size_t first = 0;
    size_t second = 0;
    int64_t gap = 3;

    while (gap < limit) {
        while (all[first].to < gap / 3) {
            first++;
        }

        while (all[second].to < gap - gap / 3) {
            second++;
        }

        Gaps one = all[first];
        Gaps other = all[second];
        int64_t to = max(gap, min(3 * one.to + 2, 3 * other.to / 2));
        int nimber = 0;

        while (nimber == one.nimber || nimber == other.nimber) {
            nimber++;
        }
        if (all.back().nimber == nimber) {
            all.back().to = to;
        } else {
            all.push_back({gap, to, nimber});
        }

        gap = to + 1;
    }

    array<int64_t, 3> totals = {};

    for (const Gaps& own : all) {
        int64_t low = limit - min(own.to, limit - 1);
        int64_t high = limit - own.from;

        if (low <= high) {
            totals[own.nimber] = (totals[own.nimber] + (low + high) * (high - low + 1) / 2) % modulo;
        }
    }

    array<int64_t, 4> ways = {1};

    for (int64_t index = 0; index < pairs; index++) {
        array<int64_t, 4> later = {};

        for (int state = 0; state < 4; state++) {
            for (int nimber = 0; nimber < 3; nimber++) {
                later[state ^ nimber] = (later[state ^ nimber] + ways[state] * totals[nimber]) % modulo;
            }
        }

        ways = later;
    }

    cout << (ways[1] + ways[2] + ways[3]) % modulo << '\n';
}
