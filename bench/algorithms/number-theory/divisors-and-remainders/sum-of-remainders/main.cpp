#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t number, most;
    cin >> number >> most;
    int64_t sum = number % modulo * (most % modulo) % modulo;
    int64_t from = 1;

    while (from <= min(number, most)) {
        int64_t times = number / from;
        int64_t to = min(most, number / times);
        int64_t size = to - from + 1;
        int64_t ends = from + to;
        (size % 2 == 0 ? size : ends) /= 2;
        int64_t line = size % modulo * (ends % modulo) % modulo;
        sum = (sum + modulo - line * (times % modulo) % modulo) % modulo;
        from = to + 1;
    }

    cout << sum << '\n';
}
