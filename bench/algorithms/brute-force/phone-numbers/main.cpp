#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cards;
    string digits;
    cin >> cards >> digits;
    cout << min<int64_t>(cards / 11, ranges::count(digits, '8')) << '\n';
}
