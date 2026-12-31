#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    string number;
    int64_t modulo;
    cin >> number >> modulo;
    array<int64_t, 10> counts = {};

    for (char digit : number) {
        counts[digit - '0']++;
    }

    // A state is how many of each digit are used, as one number.
    array<int64_t, 10> steps;
    int64_t states = 1;

    for (int digit = 0; digit < 10; digit++) {
        steps[digit] = states;
        states *= counts[digit] + 1;
    }

    vector<int64_t> ways(states * modulo);
    ways[0] = 1;

    for (int64_t state = 0; state < states; state++) {
        for (int digit = state == 0 ? 1 : 0; digit < 10; digit++) {
            if (state / steps[digit] % (counts[digit] + 1) == counts[digit]) {
                continue;
            }

            for (int64_t rest = 0; rest < modulo; rest++) {
                ways[(state + steps[digit]) * modulo + (rest * 10 + digit) % modulo] +=
                    ways[state * modulo + rest];
            }
        }
    }

    cout << ways[(states - 1) * modulo] << '\n';
}
