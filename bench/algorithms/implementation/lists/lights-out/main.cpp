#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> presses = readInts(9);

    for (int row = 0; row < 3; row++) {
        for (int column = 0; column < 3; column++) {
            int64_t sum = 0;

            for (int other = 0; other < 9; other++) {
                if (abs(row - other / 3) + abs(column - other % 3) <= 1) {
                    sum += presses[other];
                }
            }

            cout << 1 - sum % 2;
        }

        cout << '\n';
    }
}
