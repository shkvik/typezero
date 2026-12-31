#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const vector<pair<int64_t, int64_t>> ways = {{2, 2}, {1, 12}, {0, 22}};
    int64_t large, small;
    cin >> large >> small;
    int turn = 0;

    while (true) {
        int found = -1;

        for (int index = 0; index < 3 && found < 0; index++) {
            int own = turn == 0 ? index : 2 - index;

            if (ways[own].first <= large && ways[own].second <= small) {
                found = own;
            }
        }
        if (found < 0) {
            break;
        }

        large -= ways[found].first;
        small -= ways[found].second;
        turn = 1 - turn;
    }

    cout << (turn == 0 ? "Hanako" : "Ciel") << '\n';
}
