#include "../../../shared/shared.hpp"

using namespace std;

struct Game {
    vector<string> cards;
    set<array<int, 4>> seen = {};

    bool fits(int first, int second) const {
        return cards[first][0] == cards[second][0] || cards[first][1] == cards[second][1];
    }

    // Only the tops of the last three piles can differ from the cards that lay there.
    bool isPossible(int piles, int last, int middle, int third) {
        if (piles == 1) {
            return true;
        }
        if (!seen.insert({piles, last, middle, third}).second) {
            return false;
        }

        int fourth = max(0, piles - 4);

        if (fits(last, middle) && isPossible(piles - 1, last, third, fourth)) {
            return true;
        }

        return piles > 3 && fits(last, fourth) && isPossible(piles - 1, middle, third, last);
    }
};

int main() {
    int size;
    cin >> size;
    Game game{readList<string>(size)};
    bool isPossible = game.isPossible(size, size - 1, max(0, size - 2), max(0, size - 3));
    cout << (isPossible ? "YES" : "NO") << '\n';
}
