#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t from, to, base;
    cin >> from >> to >> base;
    vector<int64_t> powers;

    for (int64_t power = 1;; power *= base) {
        if (power >= from) {
            powers.push_back(power);
        }
        if (power > to / base) {
            break;
        }
    }
    if (powers.empty()) {
        cout << -1;
    }

    for (int64_t power : powers) {
        cout << power << ' ';
    }
}
