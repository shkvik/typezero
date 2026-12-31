#include "../../shared/shared.hpp"

using namespace std;

constexpr array<array<int, 3>, 8> lines = {{
    {0, 1, 2},
    {3, 4, 5},
    {6, 7, 8},
    {0, 3, 6},
    {1, 4, 7},
    {2, 5, 8},
    {0, 4, 8},
    {2, 4, 6},
}};

string verdict(const string& grid) {
    auto hasLine = [&](char mark) {
        return ranges::any_of(lines, [&](const auto& line) {
            return ranges::all_of(line, [&](int place) { return grid[place] == mark; });
        });
    };

    int64_t crosses = ranges::count(grid, 'X');
    int64_t noughts = ranges::count(grid, '0');
    bool isFirst = hasLine('X');
    bool isSecond = hasLine('0');
    int64_t lead = crosses - noughts;

    if (lead < 0 || lead > 1 || (isFirst && lead == 0) || (isSecond && lead == 1)) {
        return "illegal";
    }
    if (isFirst || isSecond) {
        return isFirst ? "the first player won" : "the second player won";
    }
    if (crosses + noughts == 9) {
        return "draw";
    }

    return lead == 0 ? "first" : "second";
}

int main() {
    string a, b, c;
    cin >> a >> b >> c;
    cout << verdict(a + b + c) << '\n';
}
