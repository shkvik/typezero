#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string cells;
    cin >> cells;
    bool isPossible = false;

    for (string order : {"ABC", "ACB", "BAC", "BCA", "CAB", "CBA"}) {
        isPossible |= cells.contains(order);
    }

    cout << (isPossible ? "Yes" : "No") << '\n';
}
