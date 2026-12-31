#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'009;

int main() {
    int64_t days, good, bad;
    cin >> days >> good >> bad;
    Factorials factorials(5000, modulo);
    int64_t ways = 0;

    for (int64_t black = 1; black <= days - 2; black++) {
        int64_t white = days - black;
        int64_t first = factorials.choose(good - 1, white - 1) * (white - 1) % modulo;
        ways = (ways + first * factorials.choose(bad - 1, black - 1)) % modulo;
    }

    cout << ways * factorials.of(good) % modulo * factorials.of(bad) % modulo << '\n';
}
