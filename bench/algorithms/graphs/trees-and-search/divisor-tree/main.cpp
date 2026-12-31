#include "../../../shared/shared.hpp"

using namespace std;

struct Tree {
    vector<int64_t> numbers;
    vector<int64_t> factors;
    int64_t primes;

    // Puts each number under one of the larger ones or on the top; `rests` is what is not used yet in each.
    int64_t smallest(int64_t index, vector<int64_t>& rests, int64_t tops, int64_t leaves) const {
        if (index == ssize(numbers)) {
            return index - primes + leaves + (tops > 1 ? 1 : 0);
        }

        int64_t number = numbers[index];
        rests.push_back(number);
        int64_t best = smallest(index + 1, rests, tops + 1, leaves + factors[index]);

        for (int64_t place = 0; place < index; place++) {
            if (rests[place] % number == 0) {
                rests[place] /= number;
                best = min(best, smallest(index + 1, rests, tops, leaves));
                rests[place] *= number;
            }
        }

        rests.pop_back();

        return best;
    }
};

int64_t factorsIn(int64_t rest) {
    int64_t result = 0;

    for (int64_t factor = 2; factor * factor <= rest; factor++) {
        while (rest % factor == 0) {
            rest /= factor;
            result++;
        }
    }

    return rest > 1 ? result + 1 : result;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    sort(numbers.rbegin(), numbers.rend());
    vector<int64_t> factors;

    for (int64_t number : numbers) {
        factors.push_back(factorsIn(number));
    }

    int64_t primes = std::count(factors.begin(), factors.end(), 1);
    vector<int64_t> rests;
    cout << Tree{numbers, factors, primes}.smallest(0, rests, 0, 0) << '\n';
}
