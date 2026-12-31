#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t sets, most;
    cin >> sets >> most;
    Factorials factorials(max(sets, most) + 1, modulo);
    int64_t total = 1;
    int64_t before = 1;

    for (int64_t length = 1; length <= min(sets, most); length++) {
        int64_t chains = power(length + 1, most - length + 1, modulo) * factorials.of(length) % modulo;
        int64_t own = (chains - before + modulo) % modulo;
        total = (total + own * factorials.arrange(sets, length)) % modulo;
        before = chains;
    }

    cout << total << '\n';
}
