#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t start, apple, up, down;
    cin >> start >> apple >> up >> down;
    int64_t left = apple - start - 8 * up;

    if (left <= 0) {
        cout << 0 << '\n';
    } else if (up <= down) {
        cout << -1 << '\n';
    } else {
        int64_t day = 12 * (up - down);
        cout << (left + day - 1) / day << '\n';
    }
}
