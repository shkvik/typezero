#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t rounds, a1, a2, a3, b1, b2, b3;
    cin >> rounds >> a1 >> a2 >> a3 >> b1 >> b2 >> b3;
    int64_t least = max({int64_t(0), a1 - b1 - b3, a2 - b2 - b1, a3 - b3 - b2});
    int64_t most = min(a1, b2) + min(a2, b3) + min(a3, b1);
    cout << least << ' ' << most << '\n';
}
