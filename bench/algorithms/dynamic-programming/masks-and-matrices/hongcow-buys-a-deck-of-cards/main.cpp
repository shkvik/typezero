#include "../../../shared/shared.hpp"

using namespace std;

constexpr int width = 121;

struct Card {
    char color;
    int64_t red;
    int64_t blue;
};

int main() {
    int64_t size;
    cin >> size;
    vector<Card> cards(size);
    int64_t allReds = 0;
    int64_t allBlues = 0;

    for (Card& card : cards) {
        cin >> card.color >> card.red >> card.blue;
        allReds += card.red;
        allBlues += card.blue;
    }

    int64_t all = 1 << size;
    // The most blue tokens that are saved, by the set of cards and the saved red tokens; -1 if it can not be.
    vector<vector<int64_t>> saved(all, vector<int64_t>(width, -1));
    saved[0][0] = 0;

    for (int64_t mask = 0; mask < all; mask++) {
        int64_t redCards = 0;
        int64_t blueCards = 0;

        for (int64_t index = 0; index < size; index++) {
            if ((mask >> index & 1) == 1) {
                (cards[index].color == 'R' ? redCards : blueCards)++;
            }
        }

        for (int64_t red = 0; red < width; red++) {
            int64_t blue = saved[mask][red];

            if (blue < 0) {
                continue;
            }

            for (int64_t index = 0; index < size; index++) {
                if ((mask >> index & 1) == 0) {
                    int64_t& goal = saved[mask | 1 << index][red + min(redCards, cards[index].red)];
                    goal = max(goal, blue + min(blueCards, cards[index].blue));
                }
            }
        }
    }

    int64_t best = allReds + allBlues;

    for (int64_t red = 0; red < width; red++) {
        if (saved[all - 1][red] >= 0) {
            best = min(best, max(allReds - red, allBlues - saved[all - 1][red]));
        }
    }

    cout << best + size << '\n';
}
