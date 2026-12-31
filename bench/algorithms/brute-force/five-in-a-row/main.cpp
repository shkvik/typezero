#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<string> field = readList<string>(10);
    vector<pair<int, int>> steps = {{0, 1}, {1, 0}, {1, 1}, {1, -1}};
    bool canWin = false;

    for (int row = 0; row < 10; row++) {
        for (int column = 0; column < 10; column++) {
            for (auto [stepRow, stepColumn] : steps) {
                string line;

                for (int index = 0; index < 5; index++) {
                    int y = row + index * stepRow;
                    int x = column + index * stepColumn;

                    if (y < 10 && x >= 0 && x < 10) {
                        line += field[y][x];
                    }
                }

                canWin |= ranges::count(line, 'X') == 4 && line.contains('.');
            }
        }
    }

    cout << (canWin ? "YES" : "NO") << '\n';
}
