#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    size_t point = text.find('.');
    size_t mark = text.find('e');
    int64_t shift = stoll(text.substr(mark + 1));
    string digits = text.substr(point + 1, mark - point - 1);
    digits.resize(max<size_t>(digits.size(), shift), '0');
    string left = text.substr(0, point) + digits.substr(0, shift);
    string right = digits.substr(shift);
    left.erase(0, min(left.find_first_not_of('0'), left.size() - 1));
    right.erase(right.find_last_not_of('0') + 1);
    cout << left << (right.empty() ? "" : ".") << right << '\n';
}
