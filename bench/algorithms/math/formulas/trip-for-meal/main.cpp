#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t visits, a, b, c;
    cin >> visits >> a >> b >> c;
    cout << (visits == 1 ? 0 : min(a, b) + (visits - 2) * min({a, b, c})) << '\n';
}
