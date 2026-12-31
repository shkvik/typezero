#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t firstRow, secondRow, firstColumn, secondColumn, main, side;
    cin >> firstRow >> secondRow >> firstColumn >> secondColumn >> main >> side;

    for (int64_t gem = 1; gem < 10; gem++) {
        int64_t right = firstRow - gem;
        int64_t lower = firstColumn - gem;
        int64_t last = main - gem;
        set<int64_t> gems = {gem, right, lower, last};
        bool fits = *gems.begin() > 0 && *gems.rbegin() < 10 && gems.size() == 4;
        bool rows = lower + last == secondRow && right + last == secondColumn;

        if (fits && rows && right + lower == side) {
            cout << gem << ' ' << right << '\n' << lower << ' ' << last << '\n';

            return 0;
        }
    }

    cout << "-1\n";
}
