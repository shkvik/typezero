#include "../../../shared/shared.hpp"

using namespace std;

void bake(vector<int64_t>& earned, int64_t weight, int64_t price, int64_t most) {
    for (int64_t bun = 0; bun < most; bun++) {
        for (int64_t rest = ssize(earned) - 1; rest >= weight; rest--) {
            earned[rest] = max(earned[rest], earned[rest - weight] + price);
        }
    }
}

int main() {
    int64_t dough, kinds, weight, price;
    cin >> dough >> kinds >> weight >> price;
    vector<int64_t> earned(dough + 1);
    bake(earned, weight, price, dough);

    for (int64_t kind = 0; kind < kinds; kind++) {
        int64_t stuffing, needed;
        cin >> stuffing >> needed >> weight >> price;
        bake(earned, weight, price, stuffing / needed);
    }

    cout << earned[dough] << '\n';
}
