#include "../../shared/shared.hpp"

using namespace std;

// The orders of letters where the first player loses: the counts of the letters split the bits of the length.
int64_t losing(int64_t length, int64_t letters, int64_t modulo) {
    Factorials factorials(length, modulo);
    vector<int64_t> bits;

    for (int64_t bit = 1; bit <= length; bit *= 2) {
        if ((length & bit) != 0) {
            bits.push_back(bit);
        }
    }

    size_t size = bits.size();
    size_t all = size_t(1) << size;
    vector<int64_t> inverses;

    for (size_t index = 0; index <= size; index++) {
        inverses.push_back(power(index, modulo - 2, modulo));
    }

    // The sums over the parts of each set of bits, by the size of the part.
    vector<vector<int64_t>> cells(all, vector<int64_t>(size + 1));

    for (size_t mask = 0; mask < all; mask++) {
        int64_t value = 0;

        for (size_t index = 0; index < size; index++) {
            value += (mask >> index & 1) == 1 ? bits[index] : 0;
        }

        cells[mask][popcount(mask)] = power(factorials.of(value), modulo - 2, modulo);
    }

    for (size_t bit = 1; bit < all; bit *= 2) {
        for (size_t mask = 0; mask < all; mask++) {
            for (size_t part = 0; (mask & bit) != 0 && part <= size; part++) {
                cells[mask][part] = (cells[mask][part] + cells[mask ^ bit][part]) % modulo;
            }
        }
    }

    int64_t total = 0;

    for (size_t mask = 0; mask < all; mask++) {
        // The power of a polynomial, each coefficient from the ones before it.
        vector<int64_t> own = {1};

        for (int64_t whole = 1; whole <= int64_t(size); whole++) {
            int64_t sum = 0;

            for (int64_t part = 1; part <= whole; part++) {
                int64_t factor = letters * part - (whole - part);
                sum = (sum + factor * (cells[mask][part] * own[whole - part] % modulo)) % modulo;
            }

            own.push_back((sum + modulo) % modulo * inverses[whole] % modulo);
        }

        total += (size - popcount(mask)) % 2 == 0 ? own[size] : modulo - own[size];
    }

    return total % modulo * factorials.of(length) % modulo;
}

int main() {
    int64_t length, letters, modulo;
    cin >> length >> letters >> modulo;
    int64_t all = power(letters, length, modulo);
    int64_t lost = length % 2 == 1 ? 0 : losing(length, letters, modulo);
    cout << (all - lost + modulo) % modulo << '\n';
}
