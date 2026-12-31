#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;
    int64_t large = max(a * d, b * c);
    int64_t unused = abs(a * d - b * c);
    int64_t divisor = gcd(large, unused);
    cout << unused / divisor << '/' << large / divisor << '\n';
}
