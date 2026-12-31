#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t rows, columns, colors;
    cin >> rows >> columns >> colors;

    if (columns == 1) {
        cout << power(colors, rows, modulo) << '\n';

        return 0;
    }

    Factorials factorials(max(rows, colors), modulo);
    int64_t most = min(rows, colors);
    vector<int64_t> middles;

    for (int64_t same = 0; same <= most; same++) {
        middles.push_back(power(same, rows * (columns - 2), modulo));
    }

    int64_t total = 0;

    for (int64_t own = 1; own <= most; own++) {
        int64_t onto = 0;

        for (int64_t used = 0; used <= own; used++) {
            int64_t part = factorials.choose(own, used) * power(used, rows, modulo) % modulo;
            onto += (own - used) % 2 == 0 ? part : modulo - part;
        }

        onto %= modulo;
        int64_t pairs = 0;

        for (int64_t same = 0; same <= own; same++) {
            int64_t ways =
                factorials.choose(own, same) * factorials.choose(colors - own, own - same) % modulo;
            pairs = (pairs + ways * middles[same]) % modulo;
        }

        int64_t sides = onto * onto % modulo * pairs % modulo;
        total = (total + sides * factorials.choose(colors, own)) % modulo;
    }

    cout << total << '\n';
}
