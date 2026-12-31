#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y;
    string commands;
    cin >> x >> y >> commands;
    vector<pair<int64_t, int64_t>> path = {{0, 0}};

    for (char command : commands) {
        auto [a, b] = path.back();
        a += command == 'R' ? 1 : command == 'L' ? -1 : 0;
        b += command == 'U' ? 1 : command == 'D' ? -1 : 0;
        path.emplace_back(a, b);
    }

    int64_t wholeX = path.back().first;
    int64_t wholeY = path.back().second;
    bool isReached = false;

    for (auto [a, b] : path) {
        int64_t dx = x - a;
        int64_t dy = y - b;
        int64_t times = wholeX != 0 ? dx / wholeX : wholeY != 0 ? dy / wholeY : 0;
        isReached |= times >= 0 && times * wholeX == dx && times * wholeY == dy;
    }

    cout << (isReached ? "Yes" : "No") << '\n';
}
