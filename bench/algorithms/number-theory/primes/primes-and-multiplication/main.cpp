#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int64_t share(int64_t prime, int64_t most) {
    int64_t count = 0;

    for (int64_t left = most / prime; left > 0; left /= prime) {
        count += left;
    }

    return power(prime, count, modulo);
}

int main() {
    int64_t rest, most;
    cin >> rest >> most;
    int64_t answer = 1;

    for (int64_t factor = 2; factor * factor <= rest; factor++) {
        if (rest % factor != 0) {
            continue;
        }

        answer = answer * share(factor, most) % modulo;

        while (rest % factor == 0) {
            rest /= factor;
        }
    }
    if (rest > 1) {
        answer = answer * share(rest, most) % modulo;
    }

    cout << answer << '\n';
}
