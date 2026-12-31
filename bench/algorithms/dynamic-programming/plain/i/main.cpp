#include "../../../shared/shared.hpp"

using namespace std;

constexpr array<int, 4> steps = {1, 25, 625, 15625};

struct Game {
    // The player who has each card.
    array<int, 36> owners;
    // If the player to move wins, -1 before it is known; a suit in a state has 0 before its nine is laid,
    // then how far it goes both ways.
    vector<int8_t> known = vector<int8_t>(2 * 390'625, -1);

    vector<int> moves(int state, int player) const {
        vector<int> found;

        for (int suit = 0; suit < 4; suit++) {
            int own = state / steps[suit] % 25;
            auto isMine = [&](int rank) {
                return owners[suit * 9 + rank] == player;
            };

            if (own == 0) {
                if (isMine(3)) {
                    found.push_back(state + steps[suit]);
                }

                continue;
            }

            int low = (own - 1) / 6;
            int high = (own - 1) % 6;

            if (low < 3 && isMine(2 - low)) {
                found.push_back(state + 6 * steps[suit]);
            }
            if (high < 5 && isMine(4 + high)) {
                found.push_back(state + steps[suit]);
            }
        }

        return found;
    }

    bool wins(int state, int player, int own, int other) {
        if (other == 0) {
            return false;
        }
        if (known[2 * state + player] != -1) {
            return known[2 * state + player] == 1;
        }

        vector<int> goals = moves(state, player);
        bool isWon =
            goals.empty()
                ? !wins(state, 1 - player, other, own)
                : ranges::any_of(goals, [&](int goal) { return !wins(goal, 1 - player, other, own - 1); });
        known[2 * state + player] = isWon ? 1 : 0;

        return isWon;
    }
};

int main() {
    Game game;
    game.owners.fill(1);

    for (const string& card : readList<string>(18)) {
        game.owners["CDSH"s.find(card[1]) * 9 + "6789TJQKA"s.find(card[0])] = 0;
    }

    cout << (game.wins(0, 0, 18, 18) ? "Alice" : "Bob") << '\n';
}
