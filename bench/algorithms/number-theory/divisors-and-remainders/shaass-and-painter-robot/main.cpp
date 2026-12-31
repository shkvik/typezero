#include "../../../shared/shared.hpp"

using namespace std;

// The direction after the walls that the robot stands at.
int64_t turned(int64_t place, int64_t size, int64_t direction) {
    if (place == 1) {
        return 1;
    }

    return place == size ? -1 : direction;
}

int64_t way(int64_t place, int64_t size, int64_t direction) {
    return direction == 1 ? size - place : place - 1;
}

int main() {
    int64_t rows, columns, x, y;
    string direction;
    cin >> rows >> columns >> x >> y >> direction;
    int64_t dx = direction[0] == 'U' ? -1 : 1;
    int64_t dy = direction[1] == 'L' ? -1 : 1;
    set<pair<int64_t, int64_t>> visited;
    int64_t paint = 1;

    for (int64_t step = 0; step < 4 * (rows + columns); step++) {
        visited.insert({x, y});

        if (int64_t(visited.size()) == rows + columns - 2) {
            cout << paint << '\n';

            return 0;
        }

        dx = turned(x, rows, dx);
        dy = turned(y, columns, dy);
        int64_t distance = min(way(x, rows, dx), way(y, columns, dy));
        x += dx * distance;
        y += dy * distance;
        paint += distance;
    }

    cout << "-1\n";
}
