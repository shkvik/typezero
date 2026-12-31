#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int64_t expected(int64_t prime, int64_t times, int64_t steps) {
    vector<int64_t> values = {1};
    vector<int64_t> shares = {1};

    for (int64_t index = 0; index < times; index++) {
        values.push_back(values.back() * (prime % modulo) % modulo);
        shares.push_back(power(index + 2, modulo - 2, modulo));
    }

    for (int64_t step = 0; step < steps; step++) {
        int64_t sum = 0;

        for (size_t index = 0; index < values.size(); index++) {
            sum = (sum + values[index]) % modulo;
            values[index] = sum * shares[index] % modulo;
        }
    }

    return values.back();
}

int main() {
    int64_t rest, steps;
    cin >> rest >> steps;
    int64_t answer = 1;

    for (int64_t factor = 2; factor * factor <= rest; factor++) {
        int64_t times = 0;

        while (rest % factor == 0) {
            rest /= factor;
            times++;
        }
        if (times > 0) {
            answer = answer * ::expected(factor, times, steps) % modulo;
        }
    }
    if (rest > 1) {
        answer = answer * ::expected(rest, 1, steps) % modulo;
    }

    cout << answer << '\n';
}
