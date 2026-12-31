#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t cards;
    cin >> cards;
    int64_t heights = 0;

    for (int64_t floors = 1; floors * (3 * floors + 1) / 2 <= cards; floors++) {
        if ((cards + floors) % 3 == 0) {
            heights++;
        }
    }

    cout << heights << '\n';
}
