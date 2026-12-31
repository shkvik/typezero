#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count;
    cin >> count;
    int64_t upper = 0;
    int64_t lower = 0;
    bool hasMixed = false;

    for (int64_t index = 0; index < count; index++) {
        int64_t x, y;
        cin >> x >> y;
        upper += x;
        lower += y;
        hasMixed |= (x + y) % 2 == 1;
    }
    if (upper % 2 == 0 && lower % 2 == 0) {
        cout << 0 << '\n';
    } else {
        cout << (upper % 2 == lower % 2 && hasMixed ? 1 : -1) << '\n';
    }
}
