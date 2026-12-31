#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, modulo;
    cin >> size >> modulo;
    vector<int64_t> blocks = {0};
    vector<int64_t> diagonals(2 * size + 2);
    vector<int64_t> sums(size + 2);
    int64_t two = 1;

    for (int64_t length = 1; length <= size; length++) {
        if (length >= 2) {
            int64_t place = length - 2;
            sums[place] = (at(sums, place - 1) + diagonals[place]) % modulo;
        }

        int64_t broken = 0;

        for (int64_t last = 1; length - 2 * last - 1 > 0; last++) {
            int64_t own = blocks[last] * sums[length - 2 * last - 1] % modulo;
            broken += own;
            diagonals[length + last] += own;
        }
        if (length > 2) {
            two = two * 2 % modulo;
        }

        int64_t own = ((two - broken) % modulo + modulo) % modulo;
        blocks.push_back(own);
        diagonals[2 * length] += own;
    }

    cout << blocks[size] << '\n';
}
