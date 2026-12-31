#include "../../../shared/shared.hpp"

using namespace std;

struct Turtle {
    string commands;
    map<tuple<size_t, int64_t, int64_t>, int64_t> known;

    int64_t farthest(size_t index, int64_t rest, int64_t direction) {
        if (rest < 0 || index == commands.size()) {
            return rest >= 0 && rest % 2 == 0 ? 0 : -1000;
        }

        auto saved = known.find({index, rest, direction});

        if (saved != known.end()) {
            return saved->second;
        }

        bool isForward = commands[index] == 'F';
        int64_t walk = direction + farthest(index + 1, isForward ? rest : rest - 1, direction);
        int64_t turn = farthest(index + 1, isForward ? rest - 1 : rest, -direction);

        return known[{index, rest, direction}] = max(walk, turn);
    }
};

int main() {
    Turtle turtle;
    int64_t changes;
    cin >> turtle.commands >> changes;
    cout << max(turtle.farthest(0, changes, 1), turtle.farthest(0, changes, -1)) << '\n';
}
