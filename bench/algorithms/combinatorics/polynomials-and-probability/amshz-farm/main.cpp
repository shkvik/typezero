#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t length, degree;
    cin >> length >> degree;
    Factorials factorials(degree, modulo);
    size_t size = bit_ceil(size_t(degree) + 1);
    vector<int64_t> signs;
    vector<int64_t> powers;

    for (int64_t index = 0; index <= degree; index++) {
        int64_t share = power(factorials.of(index), modulo - 2, modulo);
        signs.push_back(index % 2 == 0 ? share : modulo - share);
        powers.push_back(power(index, degree, modulo) * share % modulo);
    }

    vector<int64_t> parts = Series(2 * size, modulo).product(signs, powers, size);
    int64_t falling = 1;
    int64_t total = 0;

    for (int64_t taken = 1; taken <= min(degree, length); taken++) {
        falling = falling * ((length - taken + 1) % modulo) % modulo;
        int64_t rest = power(length + 1, length - taken, modulo);
        total = (total + parts[taken] * falling % modulo * rest) % modulo;
    }

    cout << total << '\n';
}
