#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string password;
    cin >> password;
    bool large = ranges::any_of(password, [](char letter) { return isupper(letter); });
    bool small = ranges::any_of(password, [](char letter) { return islower(letter); });
    bool digit = ranges::any_of(password, [](char letter) { return isdigit(letter); });
    cout << (password.size() >= 5 && large && small && digit ? "Correct" : "Too weak") << '\n';
}
