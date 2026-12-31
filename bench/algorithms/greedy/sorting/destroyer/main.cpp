#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t tests;
    cin >> tests;

    while (tests-- > 0) {
        int64_t size;
        cin >> size;
        array<int64_t, 101> counts = {};

        for (int64_t report : readInts(size)) {
            counts[report]++;
        }

        cout << (is_sorted(counts.rbegin(), counts.rend()) ? "YES" : "NO") << '\n';
    }
}
