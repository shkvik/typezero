#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string letters;
    cin >> letters;
    bool isPalindrome = letters == string(letters.rbegin(), letters.rend());
    bool isSame = letters == string(letters.size(), letters[0]);
    cout << (isSame ? 0 : letters.size() - (isPalindrome ? 1 : 0)) << '\n';
}
