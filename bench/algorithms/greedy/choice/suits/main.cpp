#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t ties, scarves, vests, jackets, first, second;
    cin >> ties >> scarves >> vests >> jackets >> first >> second;
    int64_t best = 0;

    for (int64_t suits = 0; suits <= min(ties, jackets); suits++) {
        int64_t rest = min({scarves, vests, jackets - suits});
        best = max(best, suits * first + rest * second);
    }

    cout << best << '\n';
}
