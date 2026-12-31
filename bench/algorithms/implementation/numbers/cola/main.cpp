#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t liters, halves, ones, twos;
    cin >> liters >> halves >> ones >> twos;
    int64_t ways = 0;

    for (int64_t two = 0; two <= twos && 2 * two <= liters; two++) {
        int64_t rest = liters - 2 * two;
        int64_t least = max<int64_t>(0, rest - halves / 2);
        ways += max<int64_t>(0, min(ones, rest) - least + 1);
    }

    cout << ways << '\n';
}
