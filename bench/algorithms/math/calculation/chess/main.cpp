#include "../../../shared/shared.hpp"

using namespace std;

bool isNear(const string& one, const string& other) {
    int wide = abs(one[0] - other[0]);
    int high = abs(one[1] - other[1]);

    return wide * high == 2 || wide + high == 0;
}

int main() {
    string rook, knight;
    cin >> rook >> knight;
    int64_t ways = 0;

    for (char column = 'a'; column <= 'h'; column++) {
        for (char row = '1'; row <= '8'; row++) {
            string place = {column, row};
            bool isBeaten = column == rook[0] || row == rook[1];

            if (!isBeaten && !isNear(place, rook) && !isNear(place, knight)) {
                ways++;
            }
        }
    }

    cout << ways << '\n';
}
