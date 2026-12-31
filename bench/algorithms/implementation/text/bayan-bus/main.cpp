#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t people;
    cin >> people;
    array<string, 4> rows;

    for (int column = 0; column < 11; column++) {
        for (int row = 0; row < 4; row++) {
            if (row == 2 && column > 0) {
                rows[row] += "..";
            } else {
                rows[row] += people-- > 0 ? "O." : "#.";
            }
        }
    }

    cout << "+------------------------+\n";
    cout << '|' << rows[0] << "|D|)\n";
    cout << '|' << rows[1] << "|.|\n";
    cout << '|' << rows[2] << "..|\n";
    cout << '|' << rows[3] << "|.|)\n";
    cout << "+------------------------+\n";
}
