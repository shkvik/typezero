#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, left;
    cin >> a >> b >> left;
    int64_t turn = 0;

    while (true) {
        int64_t taken = gcd(turn == 0 ? a : b, left);

        if (taken > left) {
            break;
        }

        left -= taken;
        turn = 1 - turn;
    }

    cout << 1 - turn << '\n';
}
