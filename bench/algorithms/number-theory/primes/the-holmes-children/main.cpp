#include "../../../shared/shared.hpp"

using namespace std;

int64_t totient(int64_t value) {
    int64_t left = value;
    int64_t result = value;

    for (int64_t prime = 2; prime * prime <= left; prime++) {
        if (left % prime != 0) {
            continue;
        }

        result -= result / prime;

        while (left % prime == 0) {
            left /= prime;
        }
    }

    return left > 1 ? result - result / left : result;
}

int main() {
    int64_t result, times;
    cin >> result >> times;

    for (int64_t step = 0; step < (times + 1) / 2 && result > 1; step++) {
        result = totient(result);
    }

    cout << result % 1'000'000'007 << '\n';
}
