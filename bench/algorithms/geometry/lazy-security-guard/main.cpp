#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t blocks;
    cin >> blocks;
    int64_t side = 1;

    while (side * side < blocks) {
        side++;
    }

    cout << (side * (side - 1) >= blocks ? 4 * side - 2 : 4 * side) << '\n';
}
