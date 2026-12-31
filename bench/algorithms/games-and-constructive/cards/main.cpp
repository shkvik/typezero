#include "../../shared/shared.hpp"

using namespace std;

int main() {
    size_t size;
    string cards;
    cin >> size >> cards;
    array<size_t, 3> counts;

    for (int index = 0; index < 3; index++) {
        counts[index] = ranges::count(cards, "BGR"[index]);
    }

    int64_t different = 3 - ranges::count(counts, 0);
    auto isPossible = [&](size_t own) {
        if (different != 2) {
            return different == 3 || own > 0;
        }

        return size == 2 ? own == 0 : ranges::max(counts) < size - 1 || own < 2;
    };

    for (int index = 0; index < 3; index++) {
        cout << (isPossible(counts[index]) ? string(1, "BGR"[index]) : "");
    }

    cout << '\n';
}
