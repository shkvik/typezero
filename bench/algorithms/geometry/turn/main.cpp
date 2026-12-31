#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t angle;
    cin >> angle;
    angle = (angle % 360 + 360) % 360;
    cout << (angle == 315 ? 0 : (angle + 44) / 90 % 4) << '\n';
}
