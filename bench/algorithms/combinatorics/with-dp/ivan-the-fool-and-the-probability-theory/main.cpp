#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int64_t waysFor(int64_t size) {
    int64_t now = 1;
    int64_t later = 1;

    for (int64_t step = 0; step < size; step++) {
        now = exchange(later, (now + later) % modulo);
    }

    return now;
}

int main() {
    int64_t rows, columns;
    cin >> rows >> columns;
    cout << 2 * (waysFor(rows) + waysFor(columns) - 1 + modulo) % modulo << '\n';
}
