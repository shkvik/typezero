#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<string> field = readList<string>(4);
    vector<pair<int, int>> steps = {{0, 1}, {1, 0}, {1, 1}, {1, -1}};
    bool canWin = false;

    for (int row = 0; row < 4; row++) {
        for (int column = 0; column < 4; column++) {
            for (auto [stepRow, stepColumn] : steps) {
                string line;

                for (int index = 0; index < 3; index++) {
                    int y = row + index * stepRow;
                    int x = column + index * stepColumn;

                    if (y < 4 && x >= 0 && x < 4) {
                        line += field[y][x];
                    }
                }

                canWin |= ranges::count(line, 'x') == 2 && line.contains('.');
            }
        }
    }

    cout << (canWin ? "YES" : "NO") << '\n';
}
