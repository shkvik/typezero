#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size;
    cin >> size;
    int64_t twos = bit_width(uint64_t(size)) - 1;
    auto multiples = [&](int64_t two, int64_t three) {
        return size / ((int64_t(1) << two) * (three == 1 ? 3 : 1));
    };

    // The ways to have the divisor 2^two * 3^three after some places.
    vector<array<int64_t, 2>> ways(twos + 2);
    ways[twos][0] = 1;

    if (twos > 0 && 3 << (twos - 1) <= size) {
        ways[twos - 1][1] = 1;
    }

    for (int64_t place = 1; place < size; place++) {
        for (int64_t two = 0; two <= twos; two++) {
            for (int64_t three = 0; three < 2; three++) {
                int64_t own = multiples(two, three);
                int64_t sum = ways[two][three] * max<int64_t>(0, own - place);
                sum += ways[two + 1][three] * (own - multiples(two + 1, three));

                if (three == 0) {
                    sum += ways[two][1] * (own - multiples(two, 1));
                }

                ways[two][three] = sum % modulo;
            }
        }
    }

    cout << ways[0][0] << '\n';
}
