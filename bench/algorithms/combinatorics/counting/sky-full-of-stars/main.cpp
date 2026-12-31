#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size;
    cin >> size;
    Factorials factorials(size, modulo);
    int64_t lines = 0;
    int64_t crossed = 0;
    int64_t row = 1;

    for (int64_t taken = size; taken > 0; taken--) {
        int64_t ways = factorials.choose(size, taken);
        int64_t sign = taken % 2 == 1 ? ways : modulo - ways;
        int64_t unbound = power(row, size, modulo);
        int64_t own = unbound * power(3, taken, modulo) % modulo;
        int64_t mixed = (power(row - 1, size, modulo) - unbound + modulo) % modulo;
        lines = (lines + sign * own) % modulo;
        crossed = (crossed + sign * mixed) % modulo;
        row = row * 3 % modulo;
    }

    cout << (2 * lines + 3 * crossed) % modulo << '\n';
}
