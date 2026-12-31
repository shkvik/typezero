#include "../../../shared/shared.hpp"

using namespace std;

int64_t pairsWith(int64_t sum, int64_t parity) {
    int64_t both = sum - parity;

    if (both < 0 || both % 2 == 1 || (both / 2 & parity) != 0) {
        return 0;
    }

    return (int64_t(1) << popcount(uint64_t(parity))) - (both == 0 ? 2 : 0);
}

int main() {
    int64_t sum, parity;
    cin >> sum >> parity;
    cout << pairsWith(sum, parity) << '\n';
}
