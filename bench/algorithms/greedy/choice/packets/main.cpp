#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t coins;
    cin >> coins;
    int64_t packets = 0;

    for (; coins > 0; coins /= 2) {
        packets++;
    }

    cout << packets << '\n';
}
