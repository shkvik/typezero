#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string text;
    cin >> text;
    int found = 0;

    for (char letter : text) {
        if (found < 5 && letter == "hello"[found]) {
            found++;
        }
    }

    cout << (found == 5 ? "YES" : "NO") << '\n';
}
