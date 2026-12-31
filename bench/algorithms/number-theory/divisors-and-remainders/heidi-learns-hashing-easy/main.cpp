#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hash;
    cin >> hash;
    int64_t product = hash - 1;

    for (int64_t x = 1; x * x < product; x++) {
        int64_t rest = product / x - x - 1;

        if (product % x == 0 && rest > 0 && rest % 2 == 0) {
            cout << x << ' ' << rest / 2 << '\n';

            return 0;
        }
    }

    cout << "NO\n";
}
