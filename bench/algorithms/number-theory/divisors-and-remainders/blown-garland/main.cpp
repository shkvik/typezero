#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string garland;
    cin >> garland;

    for (char color : "RBYG"s) {
        int64_t dead = 0;

        for (size_t bulb = garland.find(color) % 4; bulb < garland.size(); bulb += 4) {
            dead += garland[bulb] == '!' ? 1 : 0;
        }

        cout << dead << ' ';
    }
}
