#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t height;
    cin >> height;
    int64_t size = 1 << height;
    Factorials factorials(size, modulo);
    vector<int64_t> sums(size + 1, 1);

    for (int64_t level = height - 1; level >= 0; level--) {
        int64_t half = 1 << level;
        int64_t orders = 2 * factorials.of(half) % modulo;
        vector<int64_t> later(size + 1);

        for (int64_t player = 1; player <= size; player++) {
            int64_t own = factorials.choose(size - player - half, half - 1) * orders % modulo;
            later[player] = (later[player - 1] + own * sums[player - 1]) % modulo;
        }

        sums = later;
    }

    for (int64_t player = 0; player < size; player++) {
        cout << sums[player] << '\n';
    }
}
