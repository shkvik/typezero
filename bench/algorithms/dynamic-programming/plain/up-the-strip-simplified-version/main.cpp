#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    vector<int64_t> sums(size + 2);
    sums[size] = 1;
    int64_t ways = 1;

    for (int64_t cell = size - 1; cell >= 1; cell--) {
        ways = sums[cell + 1];

        for (int64_t factor = 2; factor * cell <= size; factor++) {
            ways += sums[factor * cell] - sums[min(size, factor * cell + factor - 1) + 1];
        }

        ways = (ways % modulo + modulo) % modulo;
        sums[cell] = (sums[cell + 1] + ways) % modulo;
    }

    cout << ways << '\n';
}
