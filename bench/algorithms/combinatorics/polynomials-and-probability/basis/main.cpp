#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t length, colors;
    cin >> length >> colors;

    if (length == 1 || colors == 1) {
        cout << "1\n";

        return 0;
    }

    vector<int64_t> shares = {1};
    vector<int64_t> sums = {1};

    for (int64_t index = 1; index <= length; index++) {
        int64_t share = shares.back() * power(index, modulo - 2, modulo) % modulo;
        shares.push_back(share);
        sums.push_back((sums.back() + (index % 2 == 0 ? share : modulo - share)) % modulo);
    }

    auto patterns = [&](int64_t size) {
        int64_t most = min(size, colors);
        int64_t total = 0;

        for (int64_t used = 1; used <= most; used++) {
            int64_t own = power(used, size, modulo) * shares[used] % modulo;
            total = (total + own * sums[most - used]) % modulo;
        }

        return total;
    };

    vector<int64_t> signs(length + 1);
    signs[1] = 1;
    int64_t answer = 0;

    for (int64_t factor = 1; factor < length; factor++) {
        if (signs[factor] == 0) {
            continue;
        }

        for (int64_t number = 2 * factor; number <= length; number += factor) {
            signs[number] -= signs[factor];
        }

        answer += signs[factor] * (patterns((length + factor - 1) / factor) - 1);
    }

    cout << (answer % modulo + modulo) % modulo << '\n';
}
