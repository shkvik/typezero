#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    cout << max({a + b + c, a * b * c, (a + b) * c, a * (b + c)}) << '\n';
}
