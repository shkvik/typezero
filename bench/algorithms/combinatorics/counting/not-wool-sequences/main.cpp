#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'009;

int main() {
    int64_t length, bits;
    cin >> length >> bits;
    int64_t all = power(2, bits, modulo);
    int64_t ways = bits < 20 && length >= 1 << bits ? 0 : 1;

    for (int64_t index = 1; index <= length; index++) {
        ways = ways * ((all - index + modulo) % modulo) % modulo;
    }

    cout << ways << '\n';
}
