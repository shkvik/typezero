#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t hand;
    cin >> hand;
    map<char, int64_t> counts;

    for (const string& row : readList<string>(4)) {
        for (char panel : row) {
            counts[panel]++;
        }
    }

    counts['.'] = 0;
    bool canPress = ranges::all_of(counts, [&](const auto& pair) { return pair.second <= 2 * hand; });
    cout << (canPress ? "YES" : "NO") << '\n';
}
