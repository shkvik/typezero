#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t x, y, steps;
    cin >> x >> y >> steps;
    int64_t spare = steps - abs(x) - abs(y);
    cout << (spare >= 0 && spare % 2 == 0 ? "Yes" : "No") << '\n';
}
