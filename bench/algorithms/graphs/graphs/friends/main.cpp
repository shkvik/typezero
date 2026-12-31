#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int count;
    cin >> count;
    array<array<bool, 6>, 6> friends = {};

    for (int index = 0; index < count; index++) {
        int first, second;
        cin >> first >> second;
        friends[first][second] = true;
        friends[second][first] = true;
    }

    bool hasTrio = false;

    for (int a = 1; a <= 5; a++) {
        for (int b = a + 1; b <= 5; b++) {
            for (int c = b + 1; c <= 5; c++) {
                hasTrio = hasTrio || (friends[a][b] == friends[b][c] && friends[b][c] == friends[a][c]);
            }
        }
    }

    cout << (hasTrio ? "WIN" : "FAIL") << '\n';
}
