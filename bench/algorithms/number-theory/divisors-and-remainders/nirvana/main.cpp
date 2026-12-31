#include "../../../shared/shared.hpp"

using namespace std;

int64_t product(int64_t value) {
    return value == 0 ? 1 : product(value / 10) * (value % 10);
}

int main() {
    int64_t most;
    cin >> most;
    int64_t best = product(most);

    for (int64_t unit = 10; unit <= most; unit *= 10) {
        best = max(best, product(most / unit * unit - 1));
    }

    cout << best << '\n';
}
