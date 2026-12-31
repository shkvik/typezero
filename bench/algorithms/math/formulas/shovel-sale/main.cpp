#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t shovels;
    cin >> shovels;
    int64_t most = 2 * shovels - 1;
    int64_t unit = 1;

    while (unit * 10 - 1 <= most) {
        unit *= 10;
    }

    int64_t pairs = 0;

    if (unit == 1) {
        pairs = shovels * (shovels - 1) / 2;
    } else {
        for (int64_t sum = unit - 1; sum <= most; sum += unit) {
            int64_t high = min(shovels, sum - 1);
            int64_t low = sum / 2 + 1;
            pairs += max<int64_t>(0, high - low + 1);
        }
    }

    cout << pairs << '\n';
}
