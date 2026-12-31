#include "../../../shared/shared.hpp"

using namespace std;

bool isPrime(int64_t value) {
    for (int64_t divisor = 2; divisor * divisor <= value; divisor++) {
        if (value % divisor == 0) {
            return false;
        }
    }

    return value > 1;
}

int64_t countUpTo(int64_t limit, int64_t factor) {
    if (factor > limit || !isPrime(factor)) {
        return 0;
    }

    int64_t rest = limit / factor;
    int64_t count = rest;

    for (int64_t smaller = 2; smaller < min(factor, rest + 1); smaller++) {
        count -= countUpTo(rest, smaller);
    }

    return count;
}

int main() {
    int64_t from, to, factor;
    cin >> from >> to >> factor;
    cout << countUpTo(to, factor) - countUpTo(from - 1, factor) << '\n';
}
