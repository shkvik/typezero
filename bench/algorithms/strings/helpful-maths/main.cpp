#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    string digits = text;
    erase(digits, '+');
    sort(digits.begin(), digits.end());

    for (size_t index = 0; index < digits.size(); index++) {
        text[2 * index] = digits[index];
    }

    cout << text << '\n';
}
