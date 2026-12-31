#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t size, most;
    cin >> size >> most;
    Factorials factorials(size, modulo);
    int64_t none = power(most - 1, size, modulo);
    int64_t total = 0;

    for (int64_t bad = 0; bad <= size; bad++) {
        int64_t row = power(most, size - bad, modulo) * power(most - 1, bad, modulo) % modulo;
        int64_t good = power((row - none + modulo) % modulo, size, modulo);
        int64_t part = factorials.choose(size, bad) * good % modulo;
        total += bad % 2 == 0 ? part : modulo - part;
    }

    cout << total % modulo << '\n';
}
