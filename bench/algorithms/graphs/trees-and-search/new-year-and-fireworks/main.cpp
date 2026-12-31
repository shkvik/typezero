#include "../../../shared/shared.hpp"

using namespace std;

constexpr int stepsX[] = {0, 1, 1, 1, 0, -1, -1, -1};
constexpr int stepsY[] = {1, 1, 0, -1, -1, -1, 0, 1};

int main() {
    int levels;
    cin >> levels;
    set<pair<int, int>> visited;
    // The parts of one level: where they start and their directions.
    set<tuple<int, int, int>> parts = {{0, 0, 0}};

    for (int time : readList<int>(levels)) {
        set<tuple<int, int, int>> later;

        for (auto [x, y, direction] : parts) {
            for (int cell = 0; cell < time; cell++) {
                visited.insert({x + cell * stepsX[direction], y + cell * stepsY[direction]});
            }

            int lastX = x + (time - 1) * stepsX[direction];
            int lastY = y + (time - 1) * stepsY[direction];

            for (int turned : {(direction + 1) % 8, (direction + 7) % 8}) {
                later.insert({lastX + stepsX[turned], lastY + stepsY[turned], turned});
            }
        }

        parts = later;
    }

    cout << visited.size() << '\n';
}
