#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr int64_t half = (modulo + 1) / 2;

int64_t times(int64_t a, int64_t b) {
    return (a % modulo) * (b % modulo) % modulo;
}

int main() {
    int64_t most;
    cin >> most;
    int64_t sixth = power(6, modulo - 2, modulo);
    int64_t last = most % modulo;
    int64_t ones = ::times(::times(last, last + 1), half);
    int64_t squares = ::times(::times(last, last + 1), ::times(2 * last + 1, sixth));
    int64_t base = (::times(last + 1, ones) - squares + modulo) % modulo;
    // Sums of the second, fourth and sixth powers of the coordinates up to each one, on both sides.
    vector<array<int64_t, 3>> sums = {{}};
    int64_t y = 0;

    while ((y + 1) * (y + 1) <= most) {
        auto [before2, before4, before6] = sums[y];
        y++;
        int64_t square = y * y % modulo;
        int64_t fourth = square * square % modulo;
        sums.push_back({
            (before2 + 2 * square) % modulo,
            (before4 + 2 * fourth) % modulo,
            (before6 + 2 * (fourth * square % modulo)) % modulo,
        });
    }

    int64_t total = 0;

    for (int64_t x = 0; x * x <= most; x++) {
        while (x * x + y * y > most) {
            y--;
        }

        int64_t x2 = x * x % modulo;
        int64_t x4 = x2 * x2 % modulo;
        int64_t x6 = x4 * x2 % modulo;
        int64_t points = 2 * y + 1;
        auto [y2, y4, y6] = sums[y];
        int64_t first = (x2 * points + y2) % modulo;
        int64_t second = (x4 * points + 2 * (x2 * y2 % modulo) + y4) % modulo;
        int64_t third = (x6 * points + 3 * (x4 * y2 % modulo) + 3 * (x2 * y4 % modulo) + y6) % modulo;
        int64_t lines = ::times(::times(last + 1, second - first + modulo), half);
        int64_t cubes = ::times(2 * third + 3 * (modulo - second) + first, sixth);
        int64_t own = (base * points - lines + cubes + modulo) % modulo;
        total = (total + (x == 0 ? own : 2 * own)) % modulo;
    }

    cout << total << '\n';
}
