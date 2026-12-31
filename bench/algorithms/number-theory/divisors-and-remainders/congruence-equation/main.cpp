#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, value, modulo, most;
    cin >> a >> value >> modulo >> most;
    int64_t inverse = power(a, modulo - 2, modulo);
    int64_t period = modulo * (modulo - 1);
    int64_t answers = 0;

    for (int64_t index = 1; index < modulo; index++) {
        value = value * inverse % modulo;
        int64_t first = index + (modulo - 1) * ((index - value + modulo) % modulo);

        if (first <= most) {
            answers += (most - first) / period + 1;
        }
    }

    cout << answers << '\n';
}
