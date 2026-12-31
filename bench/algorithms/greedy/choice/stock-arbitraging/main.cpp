#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t n, m, money;
    cin >> n >> m >> money;
    int64_t buy = ranges::min(readInts(n));
    int64_t sell = ranges::max(readInts(m));
    cout << max(money, money % buy + money / buy * sell) << '\n';
}
