#include "../../shared/shared.hpp"

using namespace std;

// The greatest common divisor with the factor of the first number that gives it.
pair<int64_t, int64_t> bezout(int64_t a, int64_t b) {
    int64_t x = 1;
    int64_t other = 0;

    while (b != 0) {
        int64_t share = a / b;
        a = exchange(b, a - share * b);
        x = exchange(other, x - share * other);
    }

    return {a, x};
}

// The pocket where a ball that goes up and to the right comes, if there is one.
optional<pair<int64_t, int64_t>> pocket(int64_t n, int64_t m, int64_t x, int64_t y) {
    auto [divisor, inverse] = bezout(n, m);

    if ((x - y) % divisor != 0) {
        return nullopt;
    }

    int64_t cycle = m / divisor;
    int64_t shift = ((x - y) / divisor % cycle + cycle) % cycle;
    int64_t turns = (inverse % cycle + cycle) % cycle * shift % cycle;

    if (turns * n <= x) {
        turns += cycle;
    }

    int64_t sides = (turns * n - x + y) / m;

    return pair(turns % 2 * n, sides % 2 * m);
}

int main() {
    int64_t n, m, x, y, dx, dy;
    cin >> n >> m >> x >> y >> dx >> dy;
    auto turned = [](bool isForward, int64_t size, int64_t place) {
        return isForward ? place : size - place;
    };

    optional<pair<int64_t, int64_t>> last;

    if (dx == 0 && (x == 0 || x == n)) {
        last = pair(x, turned(dy > 0, m, m));
    } else if (dy == 0 && (y == 0 || y == m)) {
        last = pair(turned(dx > 0, n, n), y);
    } else if (dx != 0 && dy != 0) {
        last = pocket(n, m, turned(dx > 0, n, x), turned(dy > 0, m, y));

        if (last) {
            last = pair(turned(dx > 0, n, last->first), turned(dy > 0, m, last->second));
        }
    }
    if (last) {
        cout << last->first << ' ' << last->second << '\n';
    } else {
        cout << "-1\n";
    }
}
