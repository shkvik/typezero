#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t base, left;
    cin >> base >> left;

    while (left > 0) {
        int64_t rest = left % base;

        if (rest > 1 && rest < base - 1) {
            cout << "NO\n";

            return 0;
        }

        left = left / base + (rest > 1 ? 1 : 0);
    }

    cout << "YES\n";
}
