#include "../../../shared/shared.hpp"

using namespace std;

int64_t zerosBy(int64_t number, int64_t prime, int64_t times) {
    int64_t total = 0;

    for (int64_t left = number / prime; left > 0; left /= prime) {
        total += left;
    }

    return total / times;
}

int main() {
    int64_t number, rest;
    cin >> number >> rest;
    int64_t answer = INT64_MAX;

    for (int64_t prime = 2; prime * prime <= rest; prime++) {
        int64_t times = 0;

        while (rest % prime == 0) {
            rest /= prime;
            times++;
        }
        if (times > 0) {
            answer = min(answer, zerosBy(number, prime, times));
        }
    }
    if (rest > 1) {
        answer = min(answer, zerosBy(number, rest, 1));
    }

    cout << answer << '\n';
}
