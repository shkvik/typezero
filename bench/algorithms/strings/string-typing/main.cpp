#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length;
    string text;
    cin >> length >> text;

    for (int64_t half = length / 2; half > 0; half--) {
        if (text.compare(0, half, text, half, half) == 0) {
            cout << length - half + 1 << '\n';

            return 0;
        }
    }

    cout << length << '\n';
}
