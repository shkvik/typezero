#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, left;
    cin >> size >> left;
    vector<int64_t> numbers = readInts(size);
    vector<int64_t> prices;
    int64_t balance = 0;

    for (int64_t index = 0; index + 1 < size; index++) {
        balance += numbers[index] % 2 == 0 ? 1 : -1;

        if (balance == 0) {
            prices.push_back(abs(numbers[index] - numbers[index + 1]));
        }
    }

    sort(prices.begin(), prices.end());
    int64_t cuts = 0;

    while (cuts < ssize(prices) && prices[cuts] <= left) {
        left -= prices[cuts];
        cuts++;
    }

    cout << cuts << '\n';
}
