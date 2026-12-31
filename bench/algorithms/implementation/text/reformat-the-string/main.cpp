#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string result;
    bool isStart = true;
    bool needsSpace = false;

    for (char symbol : readText()) {
        if (!isalpha(symbol)) {
            needsSpace = true;

            if (symbol != ' ') {
                result += symbol;
                isStart = symbol == '.';
            }

            continue;
        }
        if (needsSpace && !result.empty()) {
            result += ' ';
        }

        result += isStart ? toupper(symbol) : tolower(symbol);
        isStart = false;
        needsSpace = false;
    }

    cout << result << '\n';
}
