#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> lights = readInts(16);
    auto isGreen = [&](int part, int lane) {
        return lights[part % 4 * 4 + lane] == 1;
    };

    bool isPossible = false;

    for (int part = 0; part < 4; part++) {
        bool hasCar = false;

        for (int lane = 0; lane < 3; lane++) {
            hasCar |= isGreen(part, lane) || isGreen(part + lane + 1, lane);
        }

        isPossible |= isGreen(part, 3) && hasCar;
    }

    cout << (isPossible ? "YES" : "NO") << '\n';
}
