#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> cards = readInts(5);
    int64_t total = sumOf(cards);
    int64_t best = total;

    for (int64_t card : cards) {
        int64_t count = ranges::count(cards, card);

        if (count >= 2) {
            best = min(best, total - min<int64_t>(3, count) * card);
        }
    }

    cout << best << '\n';
}
