#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t points, misha, vanya;
    cin >> points >> misha >> vanya;
    int64_t first = misha / points;
    int64_t second = vanya / points;
    bool isBroken = (first == 0 && vanya % points != 0) || (second == 0 && misha % points != 0);
    cout << (isBroken ? -1 : first + second) << '\n';
}
