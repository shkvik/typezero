#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, chosen;
    cin >> size >> chosen;
    vector<int64_t> powers = {1};

    for (int64_t exponent = 0; exponent < size * size; exponent++) {
        powers.push_back(powers.back() * 2 % modulo);
    }

    vector<int64_t> ways(size + 1);
    ways[0] = 1;

    for (int64_t step = 0; step < chosen; step++) {
        vector<int64_t> later(size + 1);

        for (int64_t last = 1; last <= size; last++) {
            for (int64_t before = 0; before < last; before++) {
                int64_t own = ways[before] * (powers[last - before] - 1) % modulo;
                later[last] = (later[last] + own * powers[before * (last - before)]) % modulo;
            }
        }

        ways = later;
    }

    int64_t total = 0;

    for (int64_t last = 0; last <= size; last++) {
        total = (total + ways[last] * powers[last * (size - last)]) % modulo;
    }

    cout << total << '\n';
}
