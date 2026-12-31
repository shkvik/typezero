#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t most;
    cin >> most;
    array<int64_t, 10> counts = {};

    for (int64_t number = 0; number < most; number++) {
        counts[number % 9 + 1]++;
    }

    int64_t mistakes = 0;

    for (int a = 1; a <= 9; a++) {
        for (int b = 1; b <= 9; b++) {
            mistakes += counts[a] * counts[b] * counts[(a * b - 1) % 9 + 1];
        }
    }

    for (int64_t factor = 1; factor <= most; factor++) {
        mistakes -= most / factor;
    }

    cout << mistakes << '\n';
}
