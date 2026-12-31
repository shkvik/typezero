#include "../../shared/shared.hpp"

using namespace std;

// The Grundy numbers for a line of so many powers of one base.
constexpr array<int64_t, 30> nimbers = {0, 1, 2, 1, 4, 3, 2, 1, 5, 6,  2, 1, 8, 7,  5,
                                        9, 8, 7, 3, 4, 7, 4, 2, 1, 10, 9, 3, 6, 11, 12};

int main() {
    int64_t size;
    cin >> size;
    unordered_set<int64_t> powers;
    int64_t single = size;
    int64_t nimber = 0;

    for (int64_t base = 2; base * base <= size; base++) {
        if (powers.contains(base)) {
            continue;
        }

        int64_t line = 0;

        for (int64_t value = base; value <= size; value *= base) {
            if (value * value <= size) {
                powers.insert(value);
            }

            line++;
        }

        single -= line;
        nimber ^= nimbers[line];
    }

    cout << (nimber != single % 2 ? "Vasya" : "Petya") << '\n';
}
