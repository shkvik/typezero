#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t limit = 1'000'000;

vector<int64_t> divisorsOf(int64_t goal) {
    set<int64_t> divisors;

    for (int64_t divisor = 1; divisor * divisor <= goal; divisor++) {
        if (goal % divisor == 0) {
            divisors.insert(divisor);
            divisors.insert(goal / divisor);
        }
    }

    return {divisors.begin(), divisors.end()};
}

vector<int64_t> smallPrimes() {
    vector<bool> isComposite(limit + 1);
    vector<int64_t> primes;

    for (int64_t number = 2; number <= limit; number++) {
        if (isComposite[number]) {
            continue;
        }

        primes.push_back(number);

        for (int64_t other = number * number; other <= limit; other += number) {
            isComposite[other] = true;
        }
    }

    return primes;
}

// The prime whose power the value is, 0 if there is none.
int64_t baseOf(int64_t value, const vector<int64_t>& primes) {
    for (int64_t prime : primes) {
        if (prime * prime > value) {
            break;
        }
        if (value % prime != 0) {
            continue;
        }

        while (value % prime == 0) {
            value /= prime;
        }

        return value == 1 ? prime : 0;
    }

    return value;
}

int main() {
    int64_t goal;
    cin >> goal;
    vector<int64_t> divisors = divisorsOf(goal);
    vector<int64_t> primes = smallPrimes();
    map<int64_t, vector<int64_t>> groups;
    unordered_map<int64_t, int64_t> places;

    for (size_t index = 0; index < divisors.size(); index++) {
        places[divisors[index]] = index;

        if (divisors[index] > 2) {
            groups[baseOf(divisors[index] - 1, primes)].push_back(divisors[index]);
        }
    }

    groups.erase(0);
    vector<int64_t> ways(divisors.size());
    ways[0] = 1;

    for (const auto& [base, list] : groups) {
        for (size_t index = divisors.size(); index > 0; index--) {
            int64_t divisor = divisors[index - 1];
            int64_t sum = 0;

            for (int64_t own : list) {
                if (divisor % own == 0) {
                    sum += ways[places[divisor / own]];
                }
            }

            ways[index - 1] += sum;
        }
    }

    cout << ways.back() << '\n';
}
