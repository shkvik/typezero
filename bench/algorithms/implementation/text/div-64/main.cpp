#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string digits;
    cin >> digits;
    auto first = ranges::find(digits, '1');
    cout << (count(first, digits.end(), '0') >= 6 ? "yes" : "no") << '\n';
}
