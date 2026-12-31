#include "../../../shared/shared.hpp"

using namespace std;

deque<int64_t> readCards() {
    int64_t size;
    cin >> size;
    vector<int64_t> cards = readInts(size);

    return {cards.begin(), cards.end()};
}

int main() {
    int64_t count;
    cin >> count;
    deque<int64_t> first = readCards();
    deque<int64_t> second = readCards();
    int64_t fights = 0;

    while (!first.empty() && !second.empty() && fights < 100'000) {
        int64_t one = first.front();
        int64_t other = second.front();
        first.pop_front();
        second.pop_front();
        fights++;

        if (one > other) {
            first.insert(first.end(), {other, one});
        } else {
            second.insert(second.end(), {one, other});
        }
    }
    if (!first.empty() && !second.empty()) {
        cout << "-1\n";
    } else {
        cout << fights << ' ' << (second.empty() ? 1 : 2) << '\n';
    }
}
