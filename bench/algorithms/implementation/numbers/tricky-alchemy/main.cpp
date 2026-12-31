#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t yellow, blue, x, y, z;
    cin >> yellow >> blue >> x >> y >> z;
    cout << max<int64_t>(0, 2 * x + y - yellow) + max<int64_t>(0, y + 3 * z - blue) << '\n';
}
