#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t days, capacity;
    cin >> days >> capacity;
    vector<int64_t> requests = readInts(days);
    set<int64_t> shelf;
    int64_t cost = 0;

    for (auto day = requests.begin(); day != requests.end(); day++) {
        if (shelf.contains(*day)) {
            continue;
        }
        if (ssize(shelf) == capacity) {
            auto nextUse = [&](int64_t other) {
                return find(day, requests.end(), other);
            };

            auto isSooner = [&](int64_t one, int64_t other) {
                return nextUse(one) < nextUse(other);
            };

            shelf.erase(ranges::max_element(shelf, isSooner));
        }

        shelf.insert(*day);
        cost++;
    }

    cout << cost << '\n';
}
