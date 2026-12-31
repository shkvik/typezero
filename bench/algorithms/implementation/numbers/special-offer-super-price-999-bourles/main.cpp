#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t price, lowered;
    cin >> price >> lowered;
    int64_t best = price;
    int64_t nines = 1;

    for (int power = 0; power < 18; power++) {
        nines *= 10;
        int64_t candidate = (price + 1) / nines * nines - 1;

        if (candidate < price - lowered || candidate < 0) {
            break;
        }

        best = candidate;
    }

    cout << best << '\n';
}
