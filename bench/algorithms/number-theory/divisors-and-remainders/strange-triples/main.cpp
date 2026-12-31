#include "../../../shared/shared.hpp"

using namespace std;

vector<int64_t> divisorsOf(int64_t value) {
    vector<int64_t> divisors;

    for (int64_t divisor = 1; divisor * divisor <= value; divisor++) {
        if (value % divisor == 0) {
            divisors.push_back(divisor);

            if (divisor * divisor != value) {
                divisors.push_back(value / divisor);
            }
        }
    }

    return divisors;
}

struct Limits {
    int64_t a;
    int64_t b;
    int64_t n;

    // The triples with a divisor of a number of nines, a part of a power of ten and a scale of a.
    int64_t triples(int64_t nines, int64_t divisor, int64_t part, int64_t scale, int64_t first) const {
        int64_t extra = first * part - divisor * scale;

        if (gcd(divisor * scale, nines) != divisor) {
            return 0;
        }

        int64_t found = 0;

        for (int64_t times = 1; scale * times * first < a && extra * scale * times < part; times++) {
            int64_t shared = scale * times;
            int64_t own = times * nines / divisor;
            int64_t period = first * extra * own;

            if (10 * extra * shared < part || period >= n || period > nines || 10 * period <= nines) {
                continue;
            }

            for (int64_t whole = 10; whole <= 100'000; whole *= 10) {
                if (whole % part != 0) {
                    continue;
                }

                int64_t free = whole / part;
                int64_t second = extra * free;

                if (second * shared < b && gcd(free, own) == 1 && gcd(first, second) == 1) {
                    found++;
                }
            }
        }

        return found;
    }
};

int main() {
    Limits limits;
    cin >> limits.a >> limits.b >> limits.n;
    vector<int64_t> parts = divisorsOf(100'000);
    int64_t triples = 0;

    for (int64_t nines = 9; nines < 1'000'000'000; nines = nines * 10 + 9) {
        for (int64_t divisor : divisorsOf(nines)) {
            for (int64_t part : parts) {
                for (int64_t scale = 1; scale < limits.a; scale++) {
                    int64_t first = divisor * scale / part + 1;

                    if (first * scale >= limits.a) {
                        break;
                    }
                    if ((first * part - divisor * scale) * scale < part) {
                        triples += limits.triples(nines, divisor, part, scale, first);
                    }
                }
            }
        }
    }

    cout << triples << '\n';
}
