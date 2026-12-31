#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t steps, share;
    cin >> steps >> share;
    int64_t tenth = power(10'000, modulo - 2, modulo);
    int64_t up = share * tenth % modulo;
    int64_t down = (10'000 - share) * tenth % modulo;
    Factorials factorials(steps, modulo);
    // The chances of a good row and of a pair of them after so many steps, by the balance before.
    vector<vector<int64_t>> good(steps + 1, vector<int64_t>(steps + 2));
    vector<vector<int64_t>> pairs = good;
    int64_t all = 1;

    for (int64_t number = 0; number <= steps; number++) {
        vector<int64_t> chosen;

        for (int64_t part = 0; part <= number; part++) {
            chosen.push_back(factorials.choose(number, part));
        }

        for (int64_t balance = 0; balance + number <= steps; balance++) {
            int64_t own = number == 0 ? 1 : 0;

            for (int64_t part = 0; part < number; part++) {
                int64_t higher = up * good[part][balance + 1];
                int64_t lower = balance > 0 ? down * good[part][balance - 1] : 0;
                int64_t rest =
                    factorials.choose(number - 1, part) * pairs[number - 1 - part][balance] % modulo;
                own = (own + (higher + lower) % modulo * rest) % modulo;
            }

            good[number][balance] = own;
            int64_t both = 0;

            for (int64_t part = 0; part <= number; part++) {
                int64_t first = chosen[part] * good[part][balance] % modulo;
                both = (both + first * good[number - part][balance]) % modulo;
            }

            pairs[number][balance] = both;
        }

        all = number == 0 ? 1 : all * (2 * number - 1) % modulo;
    }

    cout << good[steps][0] * power(all, modulo - 2, modulo) % modulo << '\n';
}
