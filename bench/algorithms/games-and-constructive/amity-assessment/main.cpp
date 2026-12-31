#include "../../shared/shared.hpp"

using namespace std;

// The tiles along the circle, without the empty cell.
string circle() {
    string top, bottom;
    cin >> top >> bottom;
    ranges::reverse(bottom);
    string tiles = top + bottom;
    erase(tiles, 'X');

    return tiles;
}

int main() {
    string first = circle();
    string second = circle();
    cout << ((first + first).contains(second) ? "YES" : "NO") << '\n';
}
