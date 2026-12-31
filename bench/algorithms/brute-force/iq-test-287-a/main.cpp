#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<string> rows = readList<string>(4);
    bool passed = false;

    for (int row = 0; row < 3; row++) {
        for (int column = 0; column < 3; column++) {
            string square = rows[row].substr(column, 2) + rows[row + 1].substr(column, 2);
            passed |= ranges::count(square, '#') != 2;
        }
    }

    cout << (passed ? "YES" : "NO") << '\n';
}
