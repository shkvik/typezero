#include "../../shared/shared.hpp"

using namespace std;

int64_t largest(int64_t low, int64_t high, int64_t size) {
    int64_t best = 1;

    for (int64_t part = 1; part * part <= high; part++) {
        for (int64_t divisor : {part, high / part}) {
            if (divisor > best && high / divisor - (low - 1) / divisor >= size) {
                best = divisor;
            }
        }
    }

    return best;
}

pair<int64_t, int64_t> fibonacci(int64_t index, int64_t modulo) {
    if (index == 0) {
        return {0, 1};
    }

    auto [a, b] = fibonacci(index / 2, modulo);
    int64_t even = a * ((2 * b - a + modulo) % modulo) % modulo;
    int64_t odd = (a * a + b * b) % modulo;

    return index % 2 == 0 ? pair(even, odd) : pair(odd, (even + odd) % modulo);
}

int main() {
    int64_t modulo, low, high, size;
    cin >> modulo >> low >> high >> size;
    cout << fibonacci(largest(low, high, size), modulo).first % modulo << '\n';
}
