#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    constexpr int64_t modulo = 1'000'000'007;
    int64_t x, y, index;
    cin >> x >> y >> index;
    array<int64_t, 6> values = {x, y, y - x, -x, -y, x - y};
    cout << (values[(index - 1) % 6] % modulo + modulo) % modulo << '\n';
}
