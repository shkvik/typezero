#include "../../../shared/shared.hpp"

using namespace std;

struct Place {
    string word;
    size_t y;
    size_t x;
    bool isDown;
};

// The words: top, left, middle, center, right and low.
string crossword(const vector<string>& words) {
    const string& middle = words[2];
    const string& center = words[3];
    size_t row = words[1].size() - 1;
    size_t column = words[0].size() - 1;

    if (middle.size() != column + words[5].size() || center.size() != row + words[4].size()) {
        return "";
    }

    vector<string> field(center.size(), string(middle.size(), '.'));
    vector<Place> places = {
        {words[0], 0, 0, false},
        {words[1], 0, 0, true},
        {middle, row, 0, false},
        {center, 0, column, true},
        {words[4], row, middle.size() - 1, true},
        {words[5], center.size() - 1, column, false},
    };

    for (const auto& [word, y, x, isDown] : places) {
        for (size_t index = 0; index < word.size(); index++) {
            char& cell = isDown ? field[y + index][x] : field[y][x + index];

            if (cell != '.' && cell != word[index]) {
                return "";
            }

            cell = word[index];
        }
    }

    string text;

    for (const string& line : field) {
        text += line + '\n';
    }

    return text;
}

int main() {
    vector<string> words = readList<string>(6);
    sort(words.begin(), words.end());
    set<string> found;

    do {
        found.insert(crossword(words));
    } while (next_permutation(words.begin(), words.end()));
    found.erase("");
    cout << (found.empty() ? "Impossible" : *found.begin()) << '\n';
}
