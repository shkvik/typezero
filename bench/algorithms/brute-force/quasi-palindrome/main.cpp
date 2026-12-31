#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    cin >> digits;
    digits.erase(digits.find_last_not_of('0') + 1);
    string backwards(digits.rbegin(), digits.rend());
    cout << (digits == backwards ? "YES" : "NO") << '\n';
}
