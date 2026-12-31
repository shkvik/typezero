#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The strings where so many first letters are different and so many last ones too.
int64_t stringsWith(const Factorials& factorials, int64_t letters, int64_t length, int64_t distinct) {
    if (distinct > letters) {
        return 0;
    }

    int64_t first = factorials.arrange(letters, distinct);
    int64_t common = 2 * distinct - length;

    if (common <= 0) {
        return first * first % modulo * power(letters, -common, modulo) % modulo;
    }

    return first * factorials.arrange(letters - common, distinct - common) % modulo;
}

int main() {
    int64_t letters, wanted;
    cin >> letters >> wanted;
    Factorials factorials(letters, modulo);
    int64_t total = 0;

    for (int64_t run = 1; run <= letters; run++) {
        int64_t length = wanted + run;
        int64_t own =
            stringsWith(factorials, letters, length, run) - stringsWith(factorials, letters, length, run + 1);
        total = (total + own + modulo) % modulo;
    }

    cout << total << '\n';
}
