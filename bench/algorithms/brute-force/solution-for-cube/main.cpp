#include "../../shared/shared.hpp"

using namespace std;

const vector<vector<int>> turns = {
    {6, 2, 23, 10, 8, 4, 21, 12},   {5, 1, 24, 9, 7, 3, 22, 11},   {5, 13, 21, 17, 6, 14, 22, 18},
    {7, 15, 23, 19, 8, 16, 24, 20}, {3, 17, 10, 16, 4, 19, 9, 14}, {2, 13, 11, 20, 1, 15, 12, 18},
};

bool isSolved(const vector<int64_t>& state) {
    for (size_t index = 0; index < state.size(); index++) {
        if (state[index] != state[index - index % 4]) {
            return false;
        }
    }

    return true;
}

vector<int64_t> turned(const vector<int64_t>& colors, const vector<int>& turn, int shift) {
    vector<int64_t> state = colors;

    for (int index = 0; index < 8; index++) {
        int start = index - index % 4;
        state[turn[start + (index + shift) % 4] - 1] = colors[turn[index] - 1];
    }

    return state;
}

int main() {
    vector<int64_t> colors = readInts(24);
    bool canSolve = ranges::any_of(turns, [&](const vector<int>& turn) {
        return isSolved(turned(colors, turn, 1)) || isSolved(turned(colors, turn, 3));
    });

    cout << (canSolve ? "YES" : "NO") << '\n';
}
