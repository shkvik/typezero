#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string name;
    cin >> name;
    int64_t turns = 0;
    char place = 'a';

    for (char letter : name) {
        int64_t distance = abs(letter - place);
        turns += min(distance, 26 - distance);
        place = letter;
    }

    cout << turns << '\n';
}
