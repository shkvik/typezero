#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    cin >> digits;

    for (size_t index = 0; index < digits.size(); index++) {
        if (index > 0 || digits[index] != '9') {
            digits[index] = min<char>(digits[index], '0' + '9' - digits[index]);
        }
    }

    cout << digits << '\n';
}
