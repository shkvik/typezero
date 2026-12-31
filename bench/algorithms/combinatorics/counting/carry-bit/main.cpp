#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t length, carries;
    cin >> length >> carries;
    vector<int64_t> powers = {1};

    for (int64_t index = 0; index < length; index++) {
        powers.push_back(powers.back() * 3 % modulo);
    }
    if (carries == 0) {
        cout << powers.back() << '\n';

        return 0;
    }

    Factorials factorials(length, modulo);
    int64_t zeros = length - carries;
    int64_t total = 0;

    for (int64_t groups = 1; groups <= carries; groups++) {
        int64_t ones = factorials.choose(carries - 1, groups - 1);
        int64_t closed = factorials.choose(zeros, groups) * at(powers, length - 2 * groups);
        int64_t open = factorials.choose(zeros, groups - 1) * at(powers, length - 2 * groups + 1);
        total = (total + ones * ((closed + open) % modulo)) % modulo;
    }

    cout << total << '\n';
}
