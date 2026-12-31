#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, needed;
    cin >> size >> needed;
    unordered_map<int64_t, vector<int64_t>> steps;

    for (int64_t number : readInts(size)) {
        int64_t count = 0;

        for (int64_t value = number; value > 0; value /= 2) {
            steps[value].push_back(count);
            count++;
        }

        steps[0].push_back(count);
    }

    int64_t best = INT64_MAX;

    for (auto& [value, counts] : steps) {
        if (ssize(counts) >= needed) {
            sort(counts.begin(), counts.end());
            best = min(best, accumulate(counts.begin(), counts.begin() + needed, 0LL));
        }
    }

    cout << best << '\n';
}
