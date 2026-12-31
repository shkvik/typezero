#include "../../shared/shared.hpp"

using namespace std;

int64_t twice(const string& letters) {
    int64_t size = letters.size();
    int64_t best = 0;

    for (int64_t middle = 1; middle < size; middle++) {
        vector<vector<int64_t>> common(middle + 1, vector<int64_t>(size - middle + 1));

        for (int64_t i = 1; i <= middle; i++) {
            for (int64_t j = 1; j <= size - middle; j++) {
                bool isSame = letters[i - 1] == letters[middle + j - 1];
                common[i][j] = isSame ? common[i - 1][j - 1] + 1 : max(common[i - 1][j], common[i][j - 1]);
            }
        }

        best = max(best, common.back().back());
    }

    return 2 * best;
}

int64_t commonOfThree(const string& letters, int64_t first, int64_t second) {
    int64_t width = second - first + 1;
    int64_t depth = ssize(letters) - second + 1;
    int64_t row = width * depth;
    vector<int64_t> cells((first + 1) * row);

    for (int64_t i = 1; i <= first; i++) {
        char letter = letters[i - 1];

        for (int64_t j = 1; j < width; j++) {
            bool isPair = letter == letters[first + j - 1];

            for (int64_t k = 1; k < depth; k++) {
                int64_t cell = i * row + j * depth + k;

                if (isPair && letter == letters[second + k - 1]) {
                    cells[cell] = cells[cell - row - depth - 1] + 1;
                } else {
                    cells[cell] = max(max(cells[cell - row], cells[cell - depth]), cells[cell - 1]);
                }
            }
        }
    }

    return cells.back();
}

int64_t thrice(const string& letters) {
    int64_t size = letters.size();
    int64_t best = 0;

    for (int64_t first = 1; first < size; first++) {
        for (int64_t second = first + 1; second < size; second++) {
            if (min({first, second - first, size - second}) > best) {
                best = max(best, commonOfThree(letters, first, second));
            }
        }
    }

    return 3 * best;
}

// How many times a word can be taken from the text; "later" has the next place of each letter.
int64_t repeats(const vector<int64_t>& word, const vector<array<int64_t, 26>>& later) {
    int64_t place = 0;
    int64_t count = 0;

    while (true) {
        for (int64_t letter : word) {
            place = later[place][letter] + 1;

            if (place >= ssize(later)) {
                return count;
            }
        }

        count++;
    }
}

int64_t many(const string& letters) {
    int64_t size = letters.size();
    vector<array<int64_t, 26>> later(size + 1);
    later[size].fill(size);

    for (int64_t place = size - 1; place >= 0; place--) {
        later[place] = later[place + 1];
        later[place][letters[place] - 'a'] = place;
    }

    int64_t best = 0;
    vector<int64_t> word;

    for (int64_t start = 0; start < size; start += 16) {
        int64_t length = min<int64_t>(16, size - start);

        for (int mask = 1; mask < 1 << length; mask++) {
            word.clear();

            for (int64_t index = 0; index < length; index++) {
                if ((mask >> index & 1) == 1) {
                    word.push_back(letters[start + index] - 'a');
                }
            }

            int64_t count = repeats(word, later);

            if (count >= 2) {
                best = max(best, count * ssize(word));
            }
        }
    }

    return best;
}

int main() {
    string letters;
    cin >> letters;
    cout << max({twice(letters), thrice(letters), many(letters)}) << '\n';
}
