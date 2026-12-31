#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rest;
    cin >> rest;
    int64_t step = 1;

    while (rest > 3) {
        int64_t odd = (rest + 1) / 2;

        for (int64_t index = 0; index < odd; index++) {
            cout << step << ' ';
        }

        rest -= odd;
        step *= 2;
    }
    if (rest == 3) {
        cout << step << ' ' << step << ' ' << 3 * step << '\n';

        return 0;
    }

    for (int64_t index = 1; index <= rest; index++) {
        cout << index * step << ' ';
    }
}
