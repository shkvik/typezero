#include "../../shared/shared.hpp"

using namespace std;

string title(int64_t count, string letters) {
    int64_t last = ssize(letters) - 1;

    for (int64_t place = 0; place <= last; place++) {
        if (letters[place] == '?') {
            letters[place] = letters[last - place];
        }
        if (letters[last - place] != '?' && letters[last - place] != letters[place]) {
            return "IMPOSSIBLE";
        }
    }

    string missing;

    for (char letter = 'a'; letter < 'a' + count; letter++) {
        if (!letters.contains(letter)) {
            missing += letter;
        }
    }

    for (int64_t place = last / 2; place >= 0; place--) {
        if (letters[place] != '?') {
            continue;
        }

        char letter = 'a';

        if (!missing.empty()) {
            letter = missing.back();
            missing.pop_back();
        }

        letters[place] = letter;
        letters[last - place] = letter;
    }

    return missing.empty() ? letters : "IMPOSSIBLE";
}

int main() {
    int64_t count;
    string text;
    cin >> count >> text;
    cout << title(count, text) << '\n';
}
