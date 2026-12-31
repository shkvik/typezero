#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    char following = 'a';
    bool isPossible = true;

    for (char letter : text) {
        isPossible &= letter <= following;

        if (letter == following) {
            following++;
        }
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
