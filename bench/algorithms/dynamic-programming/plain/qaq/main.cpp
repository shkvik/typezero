#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    int64_t eyes = 0;
    int64_t mouths = 0;
    int64_t faces = 0;

    for (char letter : text) {
        if (letter == 'Q') {
            faces += mouths;
            eyes++;
        } else if (letter == 'A') {
            mouths += eyes;
        }
    }

    cout << faces << '\n';
}
