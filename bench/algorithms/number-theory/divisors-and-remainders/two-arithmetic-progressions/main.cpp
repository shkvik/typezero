#include "../../../shared/shared.hpp"

using namespace std;

// The greatest common divisor and the factor of the first number that gives it.
pair<int64_t, int64_t> solve(int64_t a, int64_t b) {
    int64_t factor = 1;
    int64_t other = 0;

    while (b != 0) {
        int64_t share = a / b;
        a = exchange(b, a - share * b);
        factor = exchange(other, factor - share * other);
    }

    return {a, factor};
}

int main() {
    int64_t step, start, otherStep, otherStart, from, to;
    cin >> step >> start >> otherStep >> otherStart >> from >> to;
    auto [common, factor] = solve(step, otherStep);
    int64_t difference = otherStart - start;

    if (difference % common != 0) {
        cout << "0\n";

        return 0;
    }

    int64_t modulo = otherStep / common;
    int64_t shift = (difference / common % modulo + modulo) % modulo;
    int64_t turned = (factor % modulo + modulo) % modulo;
    int64_t whole = step * modulo;
    int64_t first = start + step * (shift * turned % modulo);
    from = max({from, start, otherStart});

    if (first < from) {
        first += (from - first + whole - 1) / whole * whole;
    }

    cout << (first > to ? 0 : (to - first) / whole + 1) << '\n';
}
