#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'003;

int main() {
    int64_t exponent, people;
    cin >> exponent >> people;

    if (exponent < 62 && people > int64_t(1) << exponent) {
        cout << "1 1\n";

        return 0;
    }

    int64_t twos = 0;

    for (int64_t rest = (people - 1) / 2; rest > 0; rest /= 2) {
        twos += rest;
    }

    int64_t days = power(2, exponent, modulo);
    int64_t share = power(power(2, modulo - 2, modulo), twos, modulo);
    int64_t under = power(days, people - 1, modulo) * share % modulo;
    int64_t different = 0;

    if (people - 1 < modulo) {
        different = share;

        for (int64_t index = 1; index < people; index++) {
            different = different * ((days - index + 2 * modulo) % modulo) % modulo;
        }
    }

    cout << (under - different + modulo) % modulo << ' ' << under << '\n';
}
