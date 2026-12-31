#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<string> board = readList<string>(8);
    auto hasStatue = [&](int row, int column) {
        return row >= 0 && board[row][column] == 'S';
    };

    set<pair<int, int>> places = {{7, 0}};

    for (int turn = 0; turn < 8; turn++) {
        set<pair<int, int>> later;

        for (auto [fromRow, fromColumn] : places) {
            for (int row = max(0, fromRow - 1); row <= min(7, fromRow + 1); row++) {
                for (int column = max(0, fromColumn - 1); column <= min(7, fromColumn + 1); column++) {
                    if (!hasStatue(row - turn, column) && !hasStatue(row - turn - 1, column)) {
                        later.insert({row, column});
                    }
                }
            }
        }

        places = later;
    }

    cout << (places.empty() ? "LOSE" : "WIN") << '\n';
}
