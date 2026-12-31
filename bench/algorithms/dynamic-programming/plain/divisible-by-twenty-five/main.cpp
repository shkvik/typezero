#include "../../../shared/shared.hpp"

using namespace std;

// The numbers that fit the text, if the letters X have one digit.
int64_t numbersFor(const string& text, char same) {
    array<int64_t, 25> ways = {1};

    for (size_t index = 0; index < text.size(); index++) {
        char symbol = text[index] == 'X' ? same : text[index];
        array<int64_t, 25> later = {};

        for (char digit = '0'; digit <= '9'; digit++) {
            bool isOwn = symbol == '_' || symbol == digit;

            if (!isOwn || (digit == '0' && index == 0 && text.size() > 1)) {
                continue;
            }

            for (int rest = 0; rest < 25; rest++) {
                later[(rest * 10 + digit - '0') % 25] += ways[rest];
            }
        }

        ways = later;
    }

    return ways[0];
}

int main() {
    string text;
    cin >> text;
    int64_t answer = 0;

    for (char same = '0'; same <= (text.contains('X') ? '9' : '0'); same++) {
        answer += numbersFor(text, same);
    }

    cout << answer << '\n';
}
