#include "../../shared/shared.hpp"

using namespace std;

int main() {
    string recipe;
    cin >> recipe;
    vector<int64_t> kitchen = readInts(3);
    vector<int64_t> prices = readInts(3);
    int64_t rubles;
    cin >> rubles;
    array<int64_t, 3> needed = {ranges::count(recipe, 'B'), ranges::count(recipe, 'S'),
                                ranges::count(recipe, 'C')};
    int64_t low = 0;
    int64_t high = 10'000'000'000'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        int64_t cost = 0;

        for (int index = 0; index < 3; index++) {
            cost += max<int64_t>(0, needed[index] * middle - kitchen[index]) * prices[index];
        }

        (cost <= rubles ? low : high) = middle;
    }

    cout << low << '\n';
}
