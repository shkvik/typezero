#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string letters;
    cin >> letters;
    int64_t last = -1;
    int64_t jump = 0;

    for (int64_t index = 0; index < ssize(letters); index++) {
        if (string("AEIOUY").contains(letters[index])) {
            jump = max(jump, index - last);
            last = index;
        }
    }

    cout << max(jump, ssize(letters) - last) << '\n';
}
