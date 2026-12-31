#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t pegs, modulo;
    cin >> pegs >> modulo;
    Factorials factorials(pegs, modulo);
    int64_t half = pegs / 2;
    int64_t total = 0;

    for (int64_t run = half; run < 2 * half; run++) {
        int64_t unused = max<int64_t>(0, pegs - run - 2);

        for (int64_t removed = 0; removed <= unused; removed++) {
            int64_t orders = factorials.choose(unused, removed) * factorials.of(run - 1 + removed) % modulo;
            total = (total + orders * (2 * half - run)) % modulo;
        }
    }

    cout << total * pegs % modulo << '\n';
}
