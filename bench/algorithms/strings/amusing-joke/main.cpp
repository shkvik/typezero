#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string guest, host, pile;
    cin >> guest >> host >> pile;
    string names = guest + host;
    sort(names.begin(), names.end());
    sort(pile.begin(), pile.end());
    cout << (names == pile ? "YES" : "NO") << '\n';
}
