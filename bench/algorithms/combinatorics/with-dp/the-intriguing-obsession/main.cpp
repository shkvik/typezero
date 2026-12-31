#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t bridges(const Factorials& factorials, int64_t one, int64_t other) {
    int64_t ways = 0;

    for (int64_t built = 0; built <= min(one, other); built++) {
        ways = (ways + factorials.choose(one, built) * factorials.arrange(other, built)) % modulo;
    }

    return ways;
}

int main() {
    int64_t a, b, c;
    cin >> a >> b >> c;
    Factorials factorials(5000, modulo);
    int64_t first = bridges(factorials, a, b) * bridges(factorials, b, c) % modulo;
    cout << first * bridges(factorials, a, c) % modulo << '\n';
}
