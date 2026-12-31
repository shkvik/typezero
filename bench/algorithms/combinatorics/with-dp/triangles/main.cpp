#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'009;

int main() {
    int64_t levels;
    cin >> levels;
    int64_t half = 2;
    int64_t product = 1;
    int64_t twos = 4;

    for (int64_t level = 4; level <= levels; level += 2) {
        product = product * (twos - 3 + modulo) % modulo;
        twos = twos * 2 % modulo;
        half = (half + 4 * product) % modulo;
    }

    cout << 2 * (half * half + 1) % modulo << '\n';
}
