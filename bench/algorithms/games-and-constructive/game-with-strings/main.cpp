#include "../../shared/shared.hpp"

using namespace std;

struct Game {
    // For each diagonal and each letter the set of rows where the letter stands.
    vector<map<char, int>> letters;
    map<pair<size_t, int>, int64_t> known;

    static int64_t valueOf(char letter) {
        return letter == 'a' ? 1 : letter == 'b' ? -1 : 0;
    }

    // The best score that is still to come, if the word can end now in any of the rows.
    int64_t best(size_t diagonal, int mask) {
        if (diagonal + 1 == letters.size()) {
            return 0;
        }

        auto saved = known.find({diagonal, mask});

        if (saved != known.end()) {
            return saved->second;
        }

        vector<int64_t> scores;

        for (const auto& [letter, places] : letters[diagonal + 1]) {
            int rows = places & (mask | mask << 1);

            if (rows != 0) {
                scores.push_back(valueOf(letter) + best(diagonal + 1, rows));
            }
        }

        return known[{diagonal, mask}] = diagonal % 2 == 1 ? ranges::max(scores) : ranges::min(scores);
    }
};

int main() {
    size_t size;
    cin >> size;
    Game game;
    game.letters.resize(2 * size - 1);

    for (size_t row = 0; row < size; row++) {
        string line;
        cin >> line;

        for (size_t column = 0; column < size; column++) {
            game.letters[row + column][line[column]] |= 1 << row;
        }
    }

    int64_t score = Game::valueOf(game.letters[0].begin()->first) + game.best(0, 1);
    cout << (score > 0 ? "FIRST" : score < 0 ? "SECOND" : "DRAW") << '\n';
}
