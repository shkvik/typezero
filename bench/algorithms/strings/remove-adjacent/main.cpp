#include "../../shared/shared.hpp"

using namespace std;

size_t findIn(const string& letters, char letter) {
    for (size_t place = 0; place < letters.size(); place++) {
        bool isBefore = place > 0 && letters[place - 1] == letter - 1;
        bool isAfter = place + 1 < letters.size() && letters[place + 1] == letter - 1;

        if (letters[place] == letter && (isBefore || isAfter)) {
            return place;
        }
    }

    return string::npos;
}

int main() {
    int64_t size;
    string letters;
    cin >> size >> letters;

    for (char letter = 'z'; letter > 'a'; letter--) {
        for (size_t place = findIn(letters, letter); place != string::npos; place = findIn(letters, letter)) {
            letters.erase(place, 1);
        }
    }

    cout << size - ssize(letters) << '\n';
}
