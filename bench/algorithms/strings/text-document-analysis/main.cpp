#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string text;
    cin >> size >> text;
    int64_t longest = 0;
    int64_t inside = 0;
    int64_t length = 0;
    bool isInside = false;

    for (char letter : text + '_') {
        if (isalpha(letter)) {
            length++;
            continue;
        }
        if (isInside) {
            inside += length > 0 ? 1 : 0;
        } else {
            longest = max(longest, length);
        }

        length = 0;

        if (letter != '_') {
            isInside = letter == '(';
        }
    }

    cout << longest << ' ' << inside << '\n';
}
