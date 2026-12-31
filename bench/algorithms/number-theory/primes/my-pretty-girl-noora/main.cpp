#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t factor, from, to;
    cin >> factor >> from >> to;
    vector<int64_t> factors(to + 1);

    for (int64_t prime = 2; prime <= to; prime++) {
        if (factors[prime] != 0) {
            continue;
        }

        for (int64_t place = prime; place <= to; place += prime) {
            if (factors[place] == 0) {
                factors[place] = prime;
            }
        }
    }

    vector<int64_t> best(to + 1);
    int64_t total = 0;
    int64_t scale = 1;

    for (int64_t girls = 2; girls <= to; girls++) {
        int64_t group = factors[girls];
        best[girls] = (girls * (group - 1) / 2 + best[girls / group]) % modulo;

        if (girls >= from) {
            total = (total + scale * best[girls]) % modulo;
            scale = scale * factor % modulo;
        }
    }

    cout << total << '\n';
}
