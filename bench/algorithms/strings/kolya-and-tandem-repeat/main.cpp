#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string letters;
    int64_t added;
    cin >> letters >> added;
    int64_t size = letters.size();
    int64_t length = size + added;
    int64_t best = 0;

    for (int64_t start = 0; start < length; start++) {
        for (int64_t half = 1; start + 2 * half <= length; half++) {
            bool isRepeat = true;

            for (int64_t place = start; isRepeat && place < start + half && place + half < size; place++) {
                isRepeat = letters[place] == letters[place + half];
            }
            if (isRepeat) {
                best = max(best, 2 * half);
            }
        }
    }

    cout << best << '\n';
}
