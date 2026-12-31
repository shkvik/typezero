#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string word;
    cin >> word;

    if (none_of(word.begin() + 1, word.end(), [](char letter) { return islower(letter); })) {
        for (char& letter : word) {
            letter = isupper(letter) ? tolower(letter) : toupper(letter);
        }
    }

    cout << word << '\n';
}
