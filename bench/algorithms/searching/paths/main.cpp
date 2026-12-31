#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> smallest(size + 1);
    vector<int64_t> totient(size + 1);
    vector<int64_t> counts(size + 1);
    vector<int64_t> primes;
    int64_t near = 0;
    int64_t linked = 0;

    for (int64_t number = 2; number <= size; number++) {
        if (smallest[number] == 0) {
            smallest[number] = number;
            totient[number] = number - 1;
            primes.push_back(number);
        }

        int64_t own = smallest[number];

        for (int64_t prime : primes) {
            int64_t product = prime * number;

            if (prime > own || product > size) {
                break;
            }

            smallest[product] = prime;
            totient[product] = totient[number] * (prime == own ? prime : prime - 1);
        }

        near += number - 1 - totient[number];

        if (own != number || 2 * number <= size) {
            counts[own]++;
            linked++;
        }
    }

    vector<int64_t> sums(size + 1);
    partial_sum(counts.begin(), counts.end(), sums.begin());
    int64_t close = 0;

    for (int64_t prime = 2; prime <= size; prime++) {
        close += counts[prime] * sums[size / prime];

        if (prime * prime <= size) {
            close -= counts[prime];
        }
    }

    close /= 2;
    int64_t pairs = linked * (linked - 1) / 2;
    cout << near + 2 * (close - near) + 3 * (pairs - close) << '\n';
}
