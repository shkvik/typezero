#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t small = 1;
    int64_t large = 2;

    while (large < size) {
        int64_t even = small % 2 == 0 ? small : large;
        small += even + 1;
        large += even + 1;
    }

    cout << (size == small || size == large ? 1 : 0) << '\n';
}
