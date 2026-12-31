#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sum;
    cin >> sum;

    for (int64_t fours = 0; fours * 4 <= sum; fours++) {
        int64_t rest = sum - fours * 4;

        if (rest % 7 == 0) {
            cout << string(fours, '4') << string(rest / 7, '7') << '\n';

            return 0;
        }
    }

    cout << "-1\n";
}
