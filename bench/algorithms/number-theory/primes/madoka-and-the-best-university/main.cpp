#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

vector<int64_t> totients(int64_t size) {
    vector<int64_t> values(size + 1);
    iota(values.begin(), values.end(), 0);

    for (int64_t prime = 2; prime <= size; prime++) {
        if (values[prime] != prime) {
            continue;
        }

        for (int64_t place = prime; place <= size; place += prime) {
            values[place] -= values[place] / prime;
        }
    }

    return values;
}

int main() {
    int64_t total;
    cin >> total;
    vector<int64_t> phi = totients(total);
    int64_t sum = 0;

    for (int64_t divisor = 1; divisor < total; divisor++) {
        for (int64_t own = 2 * divisor; own < total; own += divisor) {
            int64_t third = total - own;
            int64_t least = third / gcd(third, divisor) * divisor;
            sum = (sum + least % modulo * phi[own / divisor]) % modulo;
        }
    }

    cout << sum << '\n';
}
