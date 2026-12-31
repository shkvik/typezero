#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t up, down, unknown;
    cin >> up >> down >> unknown;

    if (up > down + unknown) {
        cout << "+\n";
    } else if (down > up + unknown) {
        cout << "-\n";
    } else {
        cout << (up == down && unknown == 0 ? "0" : "?") << '\n';
    }
}
