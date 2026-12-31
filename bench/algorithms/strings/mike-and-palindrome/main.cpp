#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string letters;
    cin >> letters;
    size_t size = letters.size();
    int64_t different = 0;

    for (size_t index = 0; index < size / 2; index++) {
        different += letters[index] != letters[size - 1 - index] ? 1 : 0;
    }

    cout << (different == 1 || (different == 0 && size % 2 == 1) ? "YES" : "NO") << '\n';
}
