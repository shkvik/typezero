#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    const string mirrored = "8..3694705";
    string digits;
    cin >> digits;
    bool isSame = true;

    for (size_t index = 0; index < digits.size(); index++) {
        isSame &= mirrored[digits[index] - '0'] == digits[digits.size() - 1 - index];
    }

    cout << (isSame ? "Yes" : "No") << '\n';
}
