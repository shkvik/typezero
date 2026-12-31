#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string heading = readText();
    string text = readText();
    unordered_map<char, int64_t> letters;

    for (char letter : heading) {
        letters[letter]++;
    }

    bool isPossible = true;

    for (char letter : text) {
        if (letter != ' ') {
            isPossible &= --letters[letter] >= 0;
        }
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
