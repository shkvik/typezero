#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string first, second;
    cin >> first >> second;
    ranges::transform(first, first.begin(), [](char letter) { return tolower(letter); });
    ranges::transform(second, second.begin(), [](char letter) { return tolower(letter); });
    cout << (first == second ? 0 : first < second ? -1 : 1) << '\n';
}
