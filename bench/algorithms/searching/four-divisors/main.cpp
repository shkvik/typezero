#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t most;
    cin >> most;
    int64_t middle = sqrt(static_cast<double>(most));

    while (middle * middle > most) {
        middle--;
    }

    vector<int64_t> small(middle + 1);
    vector<int64_t> large(middle + 1);

    for (int64_t value = 1; value <= middle; value++) {
        small[value] = value - 1;
        large[value] = most / value - 1;
    }

    vector<int64_t> primes;

    for (int64_t prime = 2; prime <= middle; prime++) {
        int64_t before = small[prime - 1];

        if (small[prime] == before) {
            continue;
        }

        primes.push_back(prime);
        int64_t square = prime * prime;
        int64_t rest = most / prime;

        for (int64_t part = 1; part <= min(middle, most / square); part++) {
            int64_t own = part * prime;
            large[part] += before - (own <= middle ? large[own] : small[rest / part]);
        }

        for (int64_t value = middle; value >= square; value--) {
            small[value] += before - small[value / prime];
        }
    }

    int64_t total = 0;

    for (int64_t index = 0; index < ssize(primes); index++) {
        int64_t prime = primes[index];
        total += prime * prime * prime <= most ? 1 : 0;
        total += large[prime] - index - 1;
    }

    cout << total << '\n';
}
