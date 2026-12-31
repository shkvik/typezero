#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string number;
    cin >> number;
    int64_t lucky = ranges::count(number, '4') + ranges::count(number, '7');
    cout << (lucky == 4 || lucky == 7 ? "YES" : "NO") << '\n';
}
