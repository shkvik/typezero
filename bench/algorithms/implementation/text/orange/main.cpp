#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    int64_t size;
    cin >> text >> size;

    for (char& letter : text) {
        letter = tolower(letter);

        if (letter - 'a' < size) {
            letter = toupper(letter);
        }
    }

    cout << text << '\n';
}
