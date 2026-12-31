#include "../../../shared/shared.hpp"

using namespace std;

// The ways to choose some of the bears modulo 2^32: the divisors are taken out before.
uint32_t choicesOf(int64_t bears, int64_t taken) {
    vector<int64_t> factors;

    for (int64_t index = 0; index < taken; index++) {
        factors.push_back(bears - index);
    }

    for (int64_t divisor = 2; divisor <= taken; divisor++) {
        int64_t rest = divisor;

        for (int64_t& factor : factors) {
            int64_t shared = gcd(factor, rest);
            factor /= shared;
            rest /= shared;
        }
    }

    uint32_t value = 1;

    for (int64_t factor : factors) {
        value *= uint32_t(factor);
    }

    return value;
}

int main() {
    int64_t bears, places, scenarios;
    cin >> bears >> places >> scenarios;
    vector<uint32_t> ways;

    for (int64_t taken = 0; taken <= min(places, bears - 1); taken++) {
        ways.push_back(choicesOf(bears, taken));
    }

    uint32_t answer = 0;

    for (uint32_t nights = 1; nights <= scenarios; nights++) {
        uint32_t barrels = 0;

        for (size_t taken = ways.size(); taken > 0; taken--) {
            barrels = barrels * nights + ways[taken - 1];
        }

        answer ^= barrels * nights;
    }

    cout << answer << '\n';
}
