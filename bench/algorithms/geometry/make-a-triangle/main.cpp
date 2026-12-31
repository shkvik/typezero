#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    cout << max<int64_t>(0, 2 * max({a, b, c}) - a - b - c + 1) << '\n';
}
