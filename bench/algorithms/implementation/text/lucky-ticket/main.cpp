#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string digits;
    cin >> size >> digits;
    auto middle = digits.begin() + size / 2;
    bool isLucky = digits.find_first_not_of("47") == string::npos;
    bool isEqual = count(digits.begin(), middle, '4') == count(middle, digits.end(), '4');
    cout << (isLucky && isEqual ? "YES" : "NO") << '\n';
}
