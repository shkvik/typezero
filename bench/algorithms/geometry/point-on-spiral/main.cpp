#include "../../shared/shared.hpp"

using namespace std;

int main() {
    pair<int64_t, int64_t> goal;
    cin >> goal.first >> goal.second;
    pair<int64_t, int64_t> place = {0, 0};
    constexpr array<pair<int64_t, int64_t>, 4> steps = {{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}};
    int64_t turns = 0;

    for (int64_t line = 0; place != goal; line++) {
        turns = line;

        for (int64_t step = 0; step < line / 2 + 1 && place != goal; step++) {
            place = {place.first + steps[line % 4].first, place.second + steps[line % 4].second};
        }
    }

    cout << turns << '\n';
}
