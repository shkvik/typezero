#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cups, pages;
    cin >> cups >> pages;
    vector<int64_t> dosages = readInts(cups);
    sort(dosages.rbegin(), dosages.rend());

    for (int64_t days = 1; days <= cups; days++) {
        int64_t written = 0;

        for (int64_t index = 0; index < cups; index++) {
            written += max<int64_t>(0, dosages[index] - index / days);
        }
        if (written >= pages) {
            cout << days << '\n';

            return 0;
        }
    }

    cout << "-1\n";
}
