#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t ones;
    cin >> ones;
    int64_t side = 1;

    while ((side * side + 1) / 2 < ones || (ones == 3 && side < 5)) {
        side += 2;
    }

    cout << side << '\n';
}
