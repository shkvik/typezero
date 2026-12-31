#include "../../../shared/shared.hpp"

using namespace std;

pair<int64_t, int64_t> bestRoom(int64_t students, int64_t first, int64_t second) {
    int64_t needed = 6 * students;

    if (first * second >= needed) {
        return {first, second};
    }
    if (first > second) {
        auto [other, one] = bestRoom(students, second, first);

        return {one, other};
    }

    pair<int64_t, int64_t> best = {first, needed};

    for (int64_t one = first;; one++) {
        int64_t other = max(second, (needed + one - 1) / one);

        if (one * other < best.first * best.second) {
            best = {one, other};
        }
        if (one * one >= needed) {
            return best;
        }
    }
}

int main() {
    int64_t students, a, b;
    cin >> students >> a >> b;
    auto [one, other] = bestRoom(students, a, b);
    cout << one * other << '\n' << one << ' ' << other << '\n';
}
