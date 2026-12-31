#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t n, k, l, c, d, p, nl, np;
    cin >> n >> k >> l >> c >> d >> p >> nl >> np;
    cout << min({k * l / nl, c * d, p / np}) / n << '\n';
}
