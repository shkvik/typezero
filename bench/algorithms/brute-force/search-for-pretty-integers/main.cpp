#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t n, m;
    cin >> n >> m;
    vector<int64_t> first = readInts(n);
    vector<int64_t> second = readInts(m);
    sort(first.begin(), first.end());
    sort(second.begin(), second.end());

    for (int64_t digit : first) {
        if (ranges::count(second, digit) > 0) {
            cout << digit << '\n';

            return 0;
        }
    }

    cout << min(first[0], second[0]) * 10 + max(first[0], second[0]) << '\n';
}
