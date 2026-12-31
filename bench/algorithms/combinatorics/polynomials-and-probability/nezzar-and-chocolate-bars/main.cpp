#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t inverseOf(int64_t value) {
    return power(value, modulo - 2, modulo);
}

// The part with the whole power of the bar and the part with a power less by one.
struct Term {
    int64_t own;
    int64_t lower;
};

vector<Term> termsOf(int64_t bar, int64_t longest, int64_t inverseTotal, const Factorials& factorials) {
    vector<Term> terms = {{1, 0}};

    for (int64_t cuts = 1; bar - cuts * longest > 0; cuts++) {
        int64_t weight = (bar - cuts * longest) * inverseTotal % modulo;
        int64_t near = power(weight, cuts - 1, modulo) * (cuts % 2 == 0 ? 1 : modulo - 1) % modulo;
        terms.push_back({
            near * weight % modulo * inverseOf(factorials.of(cuts)) % modulo,
            near * inverseOf(factorials.of(cuts - 1)) % modulo,
        });
    }

    return terms;
}

int main() {
    int64_t size, longest;
    cin >> size >> longest;
    vector<int64_t> bars = readInts(size);
    int64_t total = sumOf(bars);
    Factorials factorials(total / longest + 2, modulo);
    int64_t inverseTotal = inverseOf(total);
    int64_t width = size + 1;
    vector<vector<int64_t>> sums(1, vector<int64_t>(width));
    sums[0][0] = 1;

    for (int64_t bar : bars) {
        vector<Term> terms = termsOf(bar, longest, inverseTotal, factorials);
        vector<vector<int64_t>> later(sums.size() + terms.size() - 1, vector<int64_t>(width));

        for (size_t cuts = 0; cuts < sums.size(); cuts++) {
            for (int64_t lower = 0; lower < width; lower++) {
                int64_t value = sums[cuts][lower];

                if (value == 0) {
                    continue;
                }

                for (size_t more = 0; more < terms.size(); more++) {
                    vector<int64_t>& goal = later[cuts + more];
                    goal[lower] = (goal[lower] + value * terms[more].own) % modulo;

                    if (lower + 1 < width) {
                        goal[lower + 1] = (goal[lower + 1] + value * terms[more].lower) % modulo;
                    }
                }
            }
        }

        sums = later;
    }

    int64_t expect = 0;

    for (int64_t cuts = 1; cuts < ssize(sums); cuts++) {
        int64_t inverse = inverseOf(cuts * longest % modulo * inverseTotal % modulo);

        for (int64_t lower = 0; lower < width && lower <= cuts; lower++) {
            int64_t degree = cuts - lower;
            int64_t scale = factorials.of(degree) * power(inverse, degree + 1, modulo) % modulo;
            expect = (expect + sums[cuts][lower] * scale) % modulo;
        }
    }

    cout << (modulo - expect) % modulo << '\n';
}
