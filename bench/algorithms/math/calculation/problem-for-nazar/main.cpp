#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int64_t sumTo(int64_t count) {
    array<int64_t, 2> counts = {};
    int64_t left = count;

    for (int stage = 0; left > 0; stage++) {
        int64_t own = min(1LL << stage, left);
        counts[stage % 2] += own;
        left -= own;
    }

    int64_t first = counts[0] % modulo;
    int64_t second = counts[1] % modulo;

    return (first * first + second * (second + 1)) % modulo;
}

int main() {
    int64_t from, to;
    cin >> from >> to;
    cout << (sumTo(to) - sumTo(from - 1) + modulo) % modulo << '\n';
}
