#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count;
    cin >> count;
    vector<string> list = readList<string>(count);
    set<string> cards(list.begin(), list.end());
    int best = 10;

    for (int mask = 0; mask < 1024; mask++) {
        auto shown = [&](int hint) {
            return (mask >> hint & 1) == 1 ? hint : -1;
        };

        set<pair<int, int>> seen;

        for (const string& card : cards) {
            int color = string("RGBYW").find(card[0]);
            int value = 5 + string("12345").find(card[1]);
            seen.emplace(shown(color), shown(value));
        }
        if (seen.size() == cards.size()) {
            best = min(best, __builtin_popcount(mask));
        }
    }

    cout << best << '\n';
}
