#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t product, base;
    cin >> product >> base;
    int64_t best = product * base + 1;

    for (int64_t rest = 1; rest < base; rest++) {
        if (product % rest == 0) {
            best = min(best, product / rest * base + rest);
        }
    }

    cout << best << '\n';
}
