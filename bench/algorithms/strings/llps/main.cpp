#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    char largest = ranges::max(text);
    cout << string(ranges::count(text, largest), largest) << '\n';
}
