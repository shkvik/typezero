#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t width, height, x, y;
    cin >> width >> height >> x >> y;
    int64_t common = gcd(x, y);
    cout << min(width / (x / common), height / (y / common)) << '\n';
}
