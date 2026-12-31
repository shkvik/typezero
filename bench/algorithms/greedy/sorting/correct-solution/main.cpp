#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string digits, answer;
    cin >> digits >> answer;
    sort(digits.begin(), digits.end());
    size_t place = digits.find_first_not_of('0');

    if (place != string::npos) {
        swap(digits[0], digits[place]);
    }

    cout << (digits == answer ? "OK" : "WRONG_ANSWER") << '\n';
}
