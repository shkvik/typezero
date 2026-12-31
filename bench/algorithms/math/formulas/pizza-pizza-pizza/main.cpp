#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t slices;
    cin >> slices;
    slices++;

    if (slices == 1) {
        cout << 0 << '\n';
    } else {
        cout << (slices % 2 == 0 ? slices / 2 : slices) << '\n';
    }
}
