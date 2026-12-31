#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first;
    string second;
    cin >> first >> second;
    reverse(second.begin(), second.end());
    cout << first + stoll(second) << '\n';
}
