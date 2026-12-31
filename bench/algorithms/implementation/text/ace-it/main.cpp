#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    int64_t sum = 1;

    for (char digit : text.substr(1)) {
        sum += digit == '0' ? 9 : digit - '0';
    }

    cout << sum << '\n';
}
