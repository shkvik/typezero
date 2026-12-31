#include "../../shared/shared.hpp"

using namespace std;

struct Game {
    int64_t limit;
    vector<pair<int64_t, int64_t>> vectors;
    map<pair<int64_t, int64_t>, bool> known;

    bool isWon(int64_t x, int64_t y) {
        if (x * x + y * y > limit * limit) {
            return true;
        }

        auto saved = known.find({x, y});

        if (saved != known.end()) {
            return saved->second;
        }

        bool result =
            ranges::any_of(vectors, [&](auto step) { return !isWon(x + step.first, y + step.second); });
        known[{x, y}] = result;

        return result;
    }
};

int main() {
    Game game;
    int64_t x, y, size;
    cin >> x >> y >> size >> game.limit;
    game.vectors.resize(size);

    for (auto& [dx, dy] : game.vectors) {
        cin >> dx >> dy;
    }

    cout << (game.isWon(x, y) ? "Anton" : "Dasha") << '\n';
}
