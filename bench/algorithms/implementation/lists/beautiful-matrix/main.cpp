#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    for (int place = 0; place < 25; place++) {
        int value;
        cin >> value;

        if (value == 1) {
            cout << abs(place / 5 - 2) + abs(place % 5 - 2) << '\n';
        }
    }
}
