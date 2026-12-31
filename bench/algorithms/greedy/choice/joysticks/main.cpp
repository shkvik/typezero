#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t low, high;
    cin >> low >> high;
    int64_t minutes = 0;

    while (low > 0 && high > 0 && (low > 1 || high > 1)) {
        if (low > high) {
            swap(low, high);
        }

        low++;
        high -= 2;
        minutes++;
    }

    cout << minutes << '\n';
}
