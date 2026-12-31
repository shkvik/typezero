#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t food, wine, height;
    cin >> food >> wine >> height;

    if (wine == 0) {
        cout << "1\n";

        return 0;
    }

    Factorials factorials(food + wine + 1, modulo);
    int64_t good = 0;

    for (int64_t stacks = 1; stacks <= food + 1 && stacks * height < wine; stacks++) {
        int64_t places = factorials.choose(food + 1, stacks);
        good = (good + places * factorials.choose(wine - stacks * height - 1, stacks - 1)) % modulo;
    }

    int64_t all = factorials.choose(food + wine, wine);
    cout << good * power(all, modulo - 2, modulo) % modulo << '\n';
}
