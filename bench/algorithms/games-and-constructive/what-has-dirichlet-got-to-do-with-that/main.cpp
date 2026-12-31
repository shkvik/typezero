#include "../../shared/shared.hpp"

using namespace std;

enum class Outcome { None, Loses, Wins, Draws };

// If there are too many ways to put the items into the boxes.
bool isOver(int64_t limit, int64_t boxes, int64_t items) {
    int64_t ways = 1;

    for (int64_t index = 0; index < items; index++) {
        ways *= boxes;

        if (ways >= limit) {
            return true;
        }
    }

    return false;
}

// The outcome when only items can be put: the game goes on until the ways are over.
Outcome lastLine(int64_t limit, int64_t boxes) {
    return (limit - boxes - 1) % 2 == 0 ? Outcome::Loses : Outcome::Wins;
}

Outcome outcomeOf(int64_t limit, int64_t boxes, int64_t items) {
    if (items == 1 && isOver(limit, boxes, 2)) {
        return lastLine(limit, boxes);
    }

    int64_t most = boxes;

    while (!isOver(limit, most, 2)) {
        most++;
    }

    // The outcomes for so many boxes, first with one item more and then with the own items; none if the game
    // is over.
    vector<Outcome> below(most + 2, Outcome::None);

    for (int64_t own = 30; own >= items; own--) {
        vector<Outcome> row(most + 2, Outcome::None);

        for (int64_t now = most; now >= boxes; now--) {
            if (isOver(limit, now, own)) {
                continue;
            }

            array<Outcome, 2> results = {row[now + 1], below[now]};

            if (now == 1 && isOver(limit, 2, own)) {
                row[now] = Outcome::Draws;
            } else if (own == 1 && now == most) {
                row[now] = lastLine(limit, now);
            } else if (ranges::contains(results, Outcome::Loses)) {
                row[now] = Outcome::Wins;
            } else {
                row[now] = ranges::contains(results, Outcome::Draws) ? Outcome::Draws : Outcome::Loses;
            }
        }

        below = row;
    }

    return below[boxes];
}

int main() {
    int64_t boxes, items, limit;
    cin >> boxes >> items >> limit;
    Outcome result = outcomeOf(limit, boxes, items);
    cout << (result == Outcome::Draws ? "Missing" : result == Outcome::Wins ? "Masha" : "Stas") << '\n';
}
