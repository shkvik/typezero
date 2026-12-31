#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t rows, columns, a, b, days;
    cin >> rows >> columns >> a >> b >> days;
    int64_t chance = a * power(b, modulo - 2, modulo) % modulo;
    int64_t rest = (1 - chance + modulo) % modulo;
    Factorials factorials(days, modulo);
    // The chances to lose so many squares from one side, and their sums.
    vector<int64_t> lost(columns);
    vector<int64_t> sums(columns + 1);

    for (int64_t hits = 0; hits < columns; hits++) {
        if (hits <= days) {
            int64_t hit = factorials.choose(days, hits) * power(chance, hits, modulo) % modulo;
            lost[hits] = hit * power(rest, days - hits, modulo) % modulo;
        }

        sums[hits + 1] = (sums[hits] + lost[hits]) % modulo;
    }

    // The chances that the last row ends not later than each column.
    vector<int64_t> before(columns + 1);
    before[columns] = 1;

    for (int64_t row = 0; row < rows; row++) {
        vector<int64_t> now(columns + 1);
        int64_t cut = 0;

        for (int64_t last = 1; last <= columns; last++) {
            cut = (cut + lost[last - 1] * before[last - 1]) % modulo;
            int64_t near = (before[columns] - before[columns - last] + modulo) % modulo;
            int64_t inside = (near * sums[last] - cut + modulo) % modulo;
            now[last] = (now[last - 1] + lost[columns - last] * inside) % modulo;
        }

        before = now;
    }

    cout << before[columns] << '\n';
}
