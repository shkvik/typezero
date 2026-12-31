#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t squares;
    cin >> squares;
    int64_t side = 0;

    while ((side + 1) * (side + 1) <= squares) {
        side++;
    }

    int64_t rest = squares - side * side;
    cout << 2 * side + (rest == 0 ? 0 : rest <= side ? 1 : 2) << '\n';
}
