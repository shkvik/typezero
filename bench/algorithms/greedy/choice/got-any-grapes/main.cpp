#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y, z, green, purple, black;
    cin >> x >> y >> z >> green >> purple >> black;
    bool isEnough = green >= x && green - x + purple >= y && green + purple + black >= x + y + z;
    cout << (isEnough ? "YES" : "NO") << '\n';
}
