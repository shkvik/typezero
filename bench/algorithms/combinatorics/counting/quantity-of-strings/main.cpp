#include "../../../shared/shared.hpp"

using namespace std;

int64_t freeLetters(int64_t length, int64_t part) {
    if (part == 1 || part > length) {
        return length;
    }

    return part == length ? (length + 1) / 2 : part % 2 + 1;
}

int main() {
    int64_t length, letters, part;
    cin >> length >> letters >> part;
    cout << power(letters, freeLetters(length, part), 1'000'000'007) << '\n';
}
