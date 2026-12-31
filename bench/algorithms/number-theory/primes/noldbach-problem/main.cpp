#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t limit, wanted;
    cin >> limit >> wanted;
    vector<int64_t> primes;

    for (int64_t value = 2; value <= limit; value++) {
        if (ranges::none_of(primes, [&](int64_t prime) { return value % prime == 0; })) {
            primes.push_back(value);
        }
    }

    set<int64_t> known(primes.begin(), primes.end());
    int64_t found = 0;

    for (size_t index = 1; index < primes.size(); index++) {
        found += known.contains(primes[index] + primes[index - 1] + 1) ? 1 : 0;
    }

    cout << (found >= wanted ? "YES" : "NO") << '\n';
}
