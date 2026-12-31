#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string brackets;
    cin >> size >> brackets;
    int64_t level = 0;
    int64_t deepest = 0;

    for (char bracket : brackets) {
        level += bracket == '[' ? 1 : -1;
        deepest = max(deepest, level);
    }

    int64_t last = 2 * deepest;
    vector<string> field(last + 1, string(4 * size, ' '));
    int64_t column = 0;

    for (int64_t index = 0; index < size; index++) {
        bool isOpen = brackets[index] == '[';

        if (!isOpen) {
            level--;
        }

        for (int64_t row = level; row <= last - level; row++) {
            field[row][column] = '|';
        }

        for (int64_t row : {level, last - level}) {
            field[row][column] = '+';
            field[row][isOpen ? column + 1 : column - 1] = '-';
        }
        if (isOpen) {
            level++;
        }

        column += isOpen && brackets[index + 1] == ']' ? 4 : 1;
    }

    for (const string& line : field) {
        cout << line.substr(0, line.find_last_not_of(' ') + 1) << '\n';
    }
}
