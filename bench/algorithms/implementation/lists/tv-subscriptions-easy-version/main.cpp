#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t size, kinds, days;
        cin >> size >> kinds >> days;
        vector<int64_t> shows = readInts(size);
        size_t best = days;

        for (auto start = shows.begin(); start + days <= shows.end(); start++) {
            best = min(best, unordered_set<int64_t>(start, start + days).size());
        }

        cout << best << '\n';
    }
}
