#include "../../../shared/series.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t depth, most, wanted;
    cin >> depth >> most >> wanted;
    int64_t size = 1;

    while (size <= max(most, wanted)) {
        size *= 2;
    }

    Series field(2 * size, modulo);
    // The ways for one string of a level by the largest number of the strings under it.
    vector<int64_t> ways(most + 1, 1);

    for (int64_t level = 1; level < depth; level++) {
        int64_t sum = sumOf(ways) % modulo;
        vector<int64_t> both = field.product(ways, ways, size);
        int64_t rest = sum * sum % modulo;

        for (int64_t value = 0; value <= most; value++) {
            ways[value] = (rest + both[value] * (most - value)) % modulo;
            rest = (rest - both[value] + modulo) % modulo;
        }
    }

    cout << field.product(ways, ways, size)[wanted] << '\n';
}
