#include "../../shared/shared.hpp"

using namespace std;

bool isVowel(char letter) {
    return string("aouie").contains(letter);
}

int main() {
    string letters;
    cin >> letters;
    letters += 'b';
    bool isFine = true;

    for (size_t index = 0; index + 1 < letters.size(); index++) {
        isFine &= isVowel(letters[index]) || letters[index] == 'n' || isVowel(letters[index + 1]);
    }

    cout << (isFine ? "YES" : "NO") << '\n';
}
