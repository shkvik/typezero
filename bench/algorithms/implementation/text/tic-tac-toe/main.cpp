#include "../../../shared/shared.hpp"

using namespace std;

// Puts "!" on the free cells of a part of the field; false if there are none.
bool mark(vector<string>& field, int64_t row, int64_t column, int64_t size) {
    bool hasPlace = false;

    for (int64_t y = row; y < row + size; y++) {
        for (int64_t x = column; x < column + size; x++) {
            if (field[y][x] == '.') {
                field[y][x] = '!';
                hasPlace = true;
            }
        }
    }

    return hasPlace;
}

int main() {
    vector<string> field(9);

    for (string& line : field) {
        for (const string& part : readList<string>(3)) {
            line += part;
        }
    }

    int64_t x, y;
    cin >> x >> y;

    if (!mark(field, (x - 1) % 3 * 3, (y - 1) % 3 * 3, 3)) {
        mark(field, 0, 0, 9);
    }

    for (int index = 0; index < 9; index++) {
        if (index % 3 == 0 && index > 0) {
            cout << '\n';
        }

        const string& line = field[index];
        cout << line.substr(0, 3) << ' ' << line.substr(3, 3) << ' ' << line.substr(6) << '\n';
    }
}
