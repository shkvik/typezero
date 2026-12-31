#include "../../../shared/shared.hpp"

using namespace std;

// The numbers of the form 4k + 1 are looked through; a place in a block is k.
constexpr int64_t blockSize = 1 << 18;

vector<int64_t> smallPrimes(int64_t limit) {
    vector<int64_t> primes;

    for (int64_t number = 3; number * number <= limit; number += 2) {
        bool isPrime = true;
        for (size_t index = 0; isPrime && index < primes.size() && primes[index] * primes[index] <= number;
             index++) {
            isPrime = number % primes[index] != 0;
        }
        if (isPrime) {
            primes.push_back(number);
        }
    }

    return primes;
}

int main() {
    int64_t low, high;
    cin >> low >> high;
    vector<int64_t> primes = smallPrimes(high);
    vector<int64_t> nexts;

    for (int64_t prime : primes) {
        nexts.push_back((prime * prime - 1) / 4);
    }

    int64_t from = max<int64_t>(1, (low + 2) / 4);
    int64_t to = (high - 1) / 4;
    int64_t days = low <= 2 && high >= 2 ? 1 : 0;

    for (int64_t block = 0; block <= to; block += blockSize) {
        vector<char> isComposite(blockSize);

        for (size_t index = 0; index < primes.size(); index++) {
            int64_t place = nexts[index] - block;

            for (; place < blockSize; place += primes[index]) {
                isComposite[place] = true;
            }

            nexts[index] = place + block;
        }

        for (int64_t place = max<int64_t>(0, from - block); place <= min(blockSize - 1, to - block);
             place++) {
            days += isComposite[place] ? 0 : 1;
        }
    }

    cout << days << '\n';
}
