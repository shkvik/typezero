#include "../../../shared/shared.hpp"

using namespace std;

int64_t colors(int64_t length) {
    for (int64_t factor = 2; factor * factor <= length; factor++) {
        if (length % factor != 0) {
            continue;
        }

        int64_t rest = length;

        while (rest % factor == 0) {
            rest /= factor;
        }

        return rest == 1 ? factor : 1;
    }

    return length;
}

int main() {
    int64_t length;
    cin >> length;
    cout << colors(length) << '\n';
}
