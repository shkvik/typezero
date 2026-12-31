#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string word;
    cin >> word;
    size_t upper = ranges::count_if(word, [](char letter) { return isupper(letter); });
    bool isUpper = 2 * upper > word.size();

    for (char& letter : word) {
        letter = isUpper ? toupper(letter) : tolower(letter);
    }

    cout << word << '\n';
}
