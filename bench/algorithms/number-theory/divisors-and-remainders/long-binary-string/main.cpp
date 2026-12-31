#include "../../../shared/shared.hpp"

using namespace std;

// Polynomials over two values, each bit is a coefficient, taken modulo one of them.
struct Field {
    int64_t polynomial;
    int degree;

    int64_t shifted(int64_t value) const {
        int64_t result = value << 1;

        return (result >> degree & 1) == 1 ? result ^ polynomial : result;
    }

    int64_t multiply(int64_t first, int64_t second) const {
        int64_t result = 0;

        for (int bit = degree; bit >= 0; bit--) {
            result = shifted(result) ^ first * (second >> bit & 1);
        }

        return result;
    }
};

// The first power of x that gives 1: small steps are kept, then giant ones look for them.
int64_t orderOf(int64_t polynomial) {
    constexpr int64_t steps = 1 << 18;

    if (polynomial == 1) {
        return 1;
    }

    Field field = {polynomial, int(bit_width(uint64_t(polynomial))) - 1};
    unordered_map<int64_t, int64_t> small;
    int64_t value = 1;

    for (int64_t step = 0; step < steps; step++) {
        small[value] = step;
        value = field.shifted(value);
    }

    int64_t giant = value;

    for (int64_t step = 1;; step++) {
        auto back = small.find(value);

        if (back != small.end()) {
            return step * steps - back->second;
        }

        value = field.multiply(value, giant);
    }
}

int main() {
    string text;
    cin >> text;
    size_t first = text.find('1');

    if (first == string::npos) {
        cout << "-1\n";

        return 0;
    }

    string digits = text.substr(first, text.rfind('1') + 1 - first);
    cout << first + 1 << ' ' << int64_t(first) + 1 + orderOf(stoll(digits, nullptr, 2)) << '\n';
}
