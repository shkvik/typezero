#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t steps;
    cin >> steps;
    vector<int32_t> sums = {0};

    for (int64_t step : readInts(steps)) {
        size_t known = sums.size();

        for (size_t mask = 0; mask < known; mask++) {
            sums.push_back(min<int64_t>(sums[mask] + step, 2'000'000'000));
        }
    }

    int64_t unlucky;
    cin >> unlucky;
    vector<int64_t> bad = readInts(unlucky);
    vector<int32_t> ways(sums.size());
    ways[0] = 1;

    for (size_t mask = 1; mask < ways.size(); mask++) {
        if (ranges::contains(bad, sums[mask])) {
            continue;
        }

        int64_t total = 0;

        for (size_t rest = mask; rest != 0; rest &= rest - 1) {
            total += ways[mask ^ (rest & -rest)];
        }

        ways[mask] = total % modulo;
    }

    cout << ways.back() << '\n';
}
