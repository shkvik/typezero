#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t most = 2'000'000'000;

int64_t choose(int64_t all, int64_t taken) {
    int64_t result = 1;

    for (int64_t index = 0; index < taken; index++) {
        result = result * (all - index) / (index + 1);

        if (result > most) {
            return most;
        }
    }

    return result;
}

// The prices of the two letters.
struct Prices {
    int64_t low;
    int64_t high;

    int64_t nodes(int64_t limit) const {
        int64_t found = 0;

        for (int64_t level = 0; level * high <= limit && found < most; level++) {
            found += choose((limit - level * high) / low + level + 1, level + 1);
        }

        return found;
    }

    int64_t cost(int64_t limit) const {
        int64_t sum = 0;

        for (int64_t level = 0; level * high <= limit; level++) {
            int64_t cheap = (limit - level * high) / low;
            int64_t found = choose(cheap + level + 1, level + 1);
            sum += found * cheap / (level + 2) * (level + 1) * low;
            sum += found * (level * high + low + high);
        }

        return sum;
    }
};

int main() {
    int64_t letters, zero, one;
    cin >> letters >> zero >> one;
    Prices prices = {min(zero, one), max(zero, one)};
    int64_t inner = letters - 1;

    if (prices.low == 0) {
        cout << prices.high * inner << '\n';

        return 0;
    }

    int64_t low = -1;
    int64_t high = prices.low * inner + 1;

    while (high - low > 1) {
        int64_t middle = low + (high - low) / 2;
        (prices.nodes(middle) <= inner ? low : high) = middle;
    }

    int64_t rest = inner - prices.nodes(low);
    cout << prices.cost(low) + rest * (low + 1 + prices.low + prices.high) << '\n';
}
