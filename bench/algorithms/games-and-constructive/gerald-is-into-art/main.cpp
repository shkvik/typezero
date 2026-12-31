#include "../../shared/shared.hpp"

using namespace std;

array<pair<int64_t, int64_t>, 2> readTurns() {
    int64_t width, height;
    cin >> width >> height;

    return {{{width, height}, {height, width}}};
}

int main() {
    auto boards = readTurns();
    auto firsts = readTurns();
    auto seconds = readTurns();
    bool fits = false;

    for (auto [width, height] : boards) {
        for (auto one : firsts) {
            for (auto other : seconds) {
                bool isInside = one.first + other.first <= width && max(one.second, other.second) <= height;
                fits = fits || isInside;
            }
        }
    }

    cout << (fits ? "YES" : "NO") << '\n';
}
