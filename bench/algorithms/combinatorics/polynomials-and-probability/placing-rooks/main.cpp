#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t size, pairs;
    cin >> size >> pairs;
    Factorials factorials(size, modulo);

    if (pairs == 0 || pairs >= size) {
        cout << (pairs == 0 ? factorials.of(size) : 0) << '\n';

        return 0;
    }

    int64_t rows = size - pairs;
    int64_t onto = 0;

    for (int64_t unused = 0; unused < rows; unused++) {
        int64_t ways = factorials.choose(rows, unused) * power(rows - unused, size, modulo) % modulo;
        onto += unused % 2 == 0 ? ways : modulo - ways;
    }

    cout << 2 * factorials.choose(size, rows) % modulo * (onto % modulo) % modulo << '\n';
}
