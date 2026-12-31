#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t vertices;
    cin >> vertices;
    int64_t whole = 1;

    while (whole <= vertices) {
        whole *= 2;
    }

    Series field(2 * whole, modulo);
    // Newton's method for the series C with exp(C) = 2C + 1 - x: each step doubles the known terms.
    vector<int64_t> known = {0, 1};

    for (int64_t size = 4; size <= whole; size *= 2) {
        known.resize(size);
        vector<int64_t> grown = field.exponent(known, size);
        vector<int64_t> over(size);
        vector<int64_t> under(size);

        for (int64_t index = 0; index < size; index++) {
            over[index] = 2 * known[index] - grown[index] + 2 * modulo;
            under[index] = (modulo - grown[index]) % modulo;
        }

        over[0]++;
        over[1]--;
        under[0] = 1;

        for (int64_t& value : over) {
            value %= modulo;
        }

        vector<int64_t> step = field.product(over, field.inverse(under, size), size);

        for (int64_t index = 0; index < size; index++) {
            known[index] = (known[index] - step[index] + modulo) % modulo;
        }
    }

    int64_t answer = 2 * known[vertices] % modulo;

    for (int64_t index = 2; index <= vertices; index++) {
        answer = answer * index % modulo;
    }

    cout << (answer - 2 + modulo) % modulo << '\n';
}
