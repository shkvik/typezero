#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t side, x, y;
    cin >> side >> x >> y;
    auto [low, high] = minmax(x, y);
    cout << (low > 0 && high < side ? 0 : low < 0 || high > side ? 2 : 1) << '\n';
}
