#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    int64_t lovely = 1;

    for (int64_t factor = 2; factor * factor <= left; factor++) {
        if (left % factor == 0) {
            lovely *= factor;
        }

        while (left % factor == 0) {
            left /= factor;
        }
    }

    cout << lovely * left << '\n';
}
