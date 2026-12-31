#include "../../../shared/shared.hpp"

using namespace std;

// The ways where the first stick is not shorter than the two others together.
int64_t broken(int64_t large, int64_t others, int64_t extra) {
    int64_t ways = 0;

    for (int64_t added = 0; added <= extra; added++) {
        int64_t rest = min(large + added - others, extra - added);

        if (rest >= 0) {
            ways += (rest + 1) * (rest + 2) / 2;
        }
    }

    return ways;
}

int main() {
    int64_t a, b, c, extra;
    cin >> a >> b >> c >> extra;
    int64_t all = (extra + 1) * (extra + 2) / 2 * (extra + 3) / 3;
    cout << all - broken(a, b + c, extra) - broken(b, a + c, extra) - broken(c, a + b, extra) << '\n';
}
