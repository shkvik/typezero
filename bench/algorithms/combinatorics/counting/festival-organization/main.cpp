#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The number a + b * sqrt(5).
struct Surd {
    int64_t a = 0;
    int64_t b = 0;

    bool operator==(const Surd&) const = default;

    Surd operator*(Surd other) const {
        return {(a * other.a + b * other.b % modulo * 5) % modulo, (a * other.b + b * other.a) % modulo};
    }

    Surd operator-(Surd other) const {
        return {(a - other.a + modulo) % modulo, (b - other.b + modulo) % modulo};
    }

    Surd scaled(int64_t factor) const {
        return {a * factor % modulo, b * factor % modulo};
    }

    Surd powered(int64_t exponent) const {
        Surd result = {1, 0};
        Surd square = *this;

        for (int64_t left = exponent; left > 0; left /= 2) {
            if (left % 2 == 1) {
                result = result * square;
            }

            square = square * square;
        }

        return result;
    }

    Surd inverse() const {
        int64_t norm = ((a * a - b * b % modulo * 5) % modulo + modulo) % modulo;

        return Surd{a, (modulo - b) % modulo}.scaled(power(norm, modulo - 2, modulo));
    }
};

constexpr Surd one = {1, 0};

Surd seriesSum(Surd ratio, int64_t from, int64_t to) {
    if (ratio == one) {
        return {(to - from + 1) % modulo, 0};
    }

    return (ratio.powered(to + 1) - ratio.powered(from)) * (ratio - one).inverse();
}

// The coefficients of x * (x - 1) * ... with so many factors.
vector<int64_t> fallingFactorial(int64_t factors) {
    vector<int64_t> terms = {1};

    for (int64_t step = 0; step < factors; step++) {
        vector<int64_t> longer(terms.size() + 1);

        for (size_t index = 0; index < terms.size(); index++) {
            longer[index + 1] = (longer[index + 1] + terms[index]) % modulo;
            longer[index] = (longer[index] + terms[index] * (modulo - step)) % modulo;
        }

        terms = longer;
    }

    return terms;
}

int main() {
    int64_t days, from, to;
    cin >> days >> from >> to;
    Factorials factorials(days, modulo);
    constexpr int64_t half = (modulo + 1) / 2;
    Surd phi = {half, half};
    Surd psi = {half, modulo - half};
    Surd root = Surd{0, 1}.inverse();
    vector<int64_t> terms = fallingFactorial(days);
    int64_t total = 0;

    for (int64_t degree = 0; degree <= days; degree++) {
        Surd sum;

        for (int64_t first = 0; first <= degree; first++) {
            Surd ratio = phi.powered(first) * psi.powered(degree - first);
            int64_t choices = factorials.choose(degree, first);
            int64_t minus = (degree - first) % 2 == 0 ? modulo - choices : choices;
            sum = sum - seriesSum(ratio, from + 2, to + 2).scaled(minus);
        }

        total = (total + terms[degree] * (sum * root.powered(degree)).a) % modulo;
    }

    cout << total * power(factorials.of(days), modulo - 2, modulo) % modulo << '\n';
}
