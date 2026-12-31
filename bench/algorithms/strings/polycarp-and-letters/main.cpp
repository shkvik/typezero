#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string text;
    cin >> size >> text;
    size_t most = 0;
    set<char> letters;

    for (char letter : text) {
        if (islower(letter)) {
            letters.insert(letter);
        } else {
            letters.clear();
        }

        most = max(most, letters.size());
    }

    cout << most << '\n';
}
