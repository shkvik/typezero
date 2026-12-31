#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

struct Linear {
    int64_t a;
    int64_t b;

    int64_t valueAt(int64_t x) const {
        return (a * x + b) % modulo;
    }

    Linear after(Linear first) const {
        return {a * first.a % modulo, valueAt(first.b)};
    }

    Linear repeated(int64_t times) const {
        if (times == 0) {
            return {1, 0};
        }

        Linear half = repeated(times / 2);
        Linear whole = half.after(half);

        return times % 2 == 0 ? whole : whole.after(*this);
    }
};

int main() {
    int64_t a, b, times, x;
    cin >> a >> b >> times >> x;
    cout << Linear{a, b}.repeated(times).valueAt(x) << '\n';
}
