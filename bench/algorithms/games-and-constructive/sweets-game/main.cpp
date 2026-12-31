#include "../../shared/shared.hpp"

using namespace std;

struct Cell {
    int x;
    int z;
};

// All the sets of neighbours in the lines of one direction.
void addMoves(set<size_t>& moves, const vector<Cell>& cells, const function<int(Cell)>& line) {
    map<int, vector<size_t>> lines;

    for (size_t index = 0; index < cells.size(); index++) {
        lines[line(cells[index])].push_back(index);
    }

    for (const auto& [key, places] : lines) {
        for (size_t from = 0; from < places.size(); from++) {
            size_t own = 0;

            for (size_t index = from; index < places.size(); index++) {
                own |= size_t(1) << places[index];
                moves.insert(own);
            }
        }
    }
}

int main() {
    vector<Cell> cells;
    size_t start = 0;

    for (int z = -2; z <= 2; z++) {
        int first = max(-2, -2 - z);

        for (int x = first; x < first + 5 - abs(z); x++) {
            char sweet;
            cin >> sweet;
            start |= size_t(sweet == 'O' ? 1 : 0) << cells.size();
            cells.push_back({x, z});
        }
    }

    set<size_t> all;
    addMoves(all, cells, [](Cell cell) { return cell.z; });
    addMoves(all, cells, [](Cell cell) { return cell.x; });
    addMoves(all, cells, [](Cell cell) { return cell.x + cell.z; });
    vector<size_t> moves(all.begin(), all.end());
    vector<char> wins(start + 1);

    for (size_t mask = 0; mask <= start; mask++) {
        wins[mask] =
            ranges::any_of(moves, [&](size_t own) { return (mask & own) == own && !wins[mask ^ own]; });
    }

    cout << (wins[start] ? "Karlsson" : "Lillebror") << '\n';
}
