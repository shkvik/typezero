#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    string bits;
    cin >> bits;
    int64_t value = 0;

    for (char bit : bits) {
        value = (value * 2 + bit - '0') % modulo;
    }

    cout << value * power(2, bits.size() - 1, modulo) % modulo << '\n';
}
