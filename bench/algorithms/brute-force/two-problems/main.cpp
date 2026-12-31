#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t points, minutes, a, b, da, db;
    cin >> points >> minutes >> a >> b >> da >> db;
    bool possible = points == 0;

    for (int64_t first = 0; first < minutes; first++) {
        int64_t one = a - first * da;
        possible |= one == points;

        for (int64_t second = 0; second < minutes; second++) {
            int64_t other = b - second * db;
            possible |= other == points || one + other == points;
        }
    }

    cout << (possible ? "YES" : "NO") << '\n';
}
