#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, patience;
    cin >> size >> patience;
    Factorials factorials(size, modulo);
    // The orders of each length where the search does not stop, over all the orders.
    vector<int64_t> shares = {1};
    int64_t window = 1;
    int64_t good = 1;

    for (int64_t length = 1; length < size; length++) {
        shares.push_back(window * power(length, modulo - 2, modulo) % modulo);
        good = (good + shares.back()) % modulo;
        window += shares.back();

        if (length >= patience) {
            window += modulo - shares[length - patience];
        }

        window %= modulo;
    }

    int64_t unchanged = good * factorials.of(size - 1) % modulo;
    cout << (factorials.of(size) - unchanged + modulo) % modulo << '\n';
}
