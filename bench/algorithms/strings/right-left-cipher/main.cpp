#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    deque<char> letters(text.begin(), text.end());

    for (size_t place = text.size(); place > 0; place--) {
        if (letters.size() % 2 == 0) {
            text[place - 1] = letters.back();
            letters.pop_back();
        } else {
            text[place - 1] = letters.front();
            letters.pop_front();
        }
    }

    cout << text << '\n';
}
