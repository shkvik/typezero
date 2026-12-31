#include "../../../shared/shared.hpp"

using namespace std;

using Cell = pair<int, int>;

int sign(int value) {
    return value > 0 ? 1 : value < 0 ? -1 : 0;
}

bool isHit(const vector<Cell>& white, Cell rook, Cell goal) {
    if (rook == goal || (rook.first != goal.first && rook.second != goal.second)) {
        return false;
    }

    int stepX = sign(goal.first - rook.first);
    int stepY = sign(goal.second - rook.second);
    Cell place = {rook.first + stepX, rook.second + stepY};

    while (place != goal) {
        if (ranges::count(white, place) > 0) {
            return false;
        }

        place = {place.first + stepX, place.second + stepY};
    }

    return true;
}

int main() {
    vector<Cell> cells;

    for (const string& name : readList<string>(4)) {
        cells.emplace_back(name[0] - 'a', name[1] - '1');
    }

    Cell black = cells.back();
    cells.pop_back();
    Cell king = cells[2];
    bool isMate = true;

    for (int x = max(0, black.first - 1); x <= min(7, black.first + 1); x++) {
        for (int y = max(0, black.second - 1); y <= min(7, black.second + 1); y++) {
            bool isNear = abs(x - king.first) <= 1 && abs(y - king.second) <= 1;
            isMate &= isNear || isHit(cells, cells[0], {x, y}) || isHit(cells, cells[1], {x, y});
        }
    }

    cout << (isMate ? "CHECKMATE" : "OTHER") << '\n';
}
