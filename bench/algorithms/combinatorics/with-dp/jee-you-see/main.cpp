#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The arrays with the given xor and a sum up to the limit, bit after bit from the highest one.
int64_t upTo(const Factorials& factorials, int64_t size, int64_t parity, int64_t limit) {
    int64_t most = 2 * size + 2;
    vector<int64_t> ways(most + 1);
    ways[0] = 1;

    for (int bit = 60; bit >= 0; bit--) {
        vector<int64_t> later(most + 1);

        for (int64_t rest = 0; rest <= most; rest++) {
            if (ways[rest] == 0) {
                continue;
            }

            int64_t room = min(most, 2 * rest + (limit >> bit & 1));

            for (int64_t ones = parity >> bit & 1; ones <= min(room, size); ones += 2) {
                later[room - ones] =
                    (later[room - ones] + ways[rest] * factorials.choose(size, ones)) % modulo;
            }
        }

        ways = later;
    }

    return sumOf(ways) % modulo;
}

int main() {
    int64_t size, low, high, parity;
    cin >> size >> low >> high >> parity;
    Factorials factorials(size, modulo);
    int64_t below = upTo(factorials, size, parity, low - 1);
    cout << (upTo(factorials, size, parity, high) - below + modulo) % modulo << '\n';
}
