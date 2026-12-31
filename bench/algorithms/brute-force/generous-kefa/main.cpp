#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t balloons, friends;
    string colors;
    cin >> balloons >> friends >> colors;
    unordered_map<char, int64_t> counts;

    for (char color : colors) {
        counts[color]++;
    }

    bool fits = ranges::all_of(counts, [&](const auto& pair) { return pair.second <= friends; });
    cout << (fits ? "YES" : "NO") << '\n';
}
