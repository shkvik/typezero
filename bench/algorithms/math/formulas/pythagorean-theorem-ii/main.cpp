#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t longest;
    cin >> longest;
    int64_t triangles = 0;

    for (int64_t m = 2; m * m < longest; m++) {
        for (int64_t k = m % 2 + 1; k < m && m * m + k * k <= longest; k += 2) {
            if (gcd(m, k) == 1) {
                triangles += longest / (m * m + k * k);
            }
        }
    }

    cout << triangles << '\n';
}
