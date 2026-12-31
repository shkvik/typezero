#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string table;
    cin >> table;
    bool canPlay = false;

    for (const string& card : readList<string>(5)) {
        canPlay |= card[0] == table[0] || card[1] == table[1];
    }

    cout << (canPlay ? "YES" : "NO") << '\n';
}
