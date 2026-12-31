#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t twos, threes;
    cin >> twos >> threes;
    int64_t height = 0;

    while (height / 2 < twos || height / 3 < threes || height / 2 + height / 3 - height / 6 < twos + threes) {
        height++;
    }

    cout << height << '\n';
}
