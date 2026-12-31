#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string text;
    cin >> size >> text;
    set<char> letters;

    for (char letter : text) {
        letters.insert(tolower(letter));
    }

    cout << (letters.size() == 26 ? "YES" : "NO") << '\n';
}
