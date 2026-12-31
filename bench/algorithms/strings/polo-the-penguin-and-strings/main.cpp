#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length, distinct;
    cin >> length >> distinct;

    if (distinct > length || (distinct == 1 && length > 1)) {
        cout << "-1\n";
    } else if (distinct == 1) {
        cout << "a\n";
    } else {
        int64_t pairs = length - distinct + 2;

        for (int64_t index = 0; index < pairs; index++) {
            cout << (index % 2 == 0 ? 'a' : 'b');
        }

        cout << string("cdefghijklmnopqrstuvwxyz").substr(0, distinct - 2) << '\n';
    }
}
