#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t unit = 1;
    int64_t b = 0;

    while (first > 0 || second > 0) {
        b += (second % 3 - first % 3 + 3) % 3 * unit;
        first /= 3;
        second /= 3;
        unit *= 3;
    }

    cout << b << '\n';
}
