#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    size_t place = 0;

    while (place < text.size() && text[place] == '1') {
        place++;

        for (int fours = 0; fours < 2 && place < text.size() && text[place] == '4'; fours++) {
            place++;
        }
    }

    cout << (place == text.size() ? "YES" : "NO") << '\n';
}
