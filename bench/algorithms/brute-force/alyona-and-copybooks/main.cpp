#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t have, one, two, three;
    cin >> have >> one >> two >> three;
    int64_t best = INT64_MAX;

    for (int64_t a = 0; a < 4; a++) {
        for (int64_t b = 0; b < 4; b++) {
            for (int64_t c = 0; c < 4; c++) {
                if ((have + a + 2 * b + 3 * c) % 4 == 0) {
                    best = min(best, a * one + b * two + c * three);
                }
            }
        }
    }

    cout << best << '\n';
}
