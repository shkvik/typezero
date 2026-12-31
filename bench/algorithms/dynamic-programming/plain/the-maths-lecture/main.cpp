#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t length, divisor, modulo;
    cin >> length >> divisor >> modulo;
    // The ends of numbers by their rests, while no end is divisible.
    vector<int64_t> states(divisor);
    states[0] = 1 % modulo;
    int64_t shift = 1 % divisor;
    int64_t answer = 0;

    for (int64_t place = 1; place <= length; place++) {
        int64_t rest = length - place;
        int64_t starts = rest == 0 ? 1 : 9 * power(10, rest - 1, modulo) % modulo;
        vector<int64_t> later(divisor);

        for (int64_t digit = 0; digit < 10; digit++) {
            for (int64_t before = 0; before < divisor; before++) {
                int64_t after = (before + digit * shift) % divisor;

                if (after != 0 || (before == 0 && digit == 0)) {
                    later[after] = (later[after] + states[before]) % modulo;
                } else if (rest > 0 || digit > 0) {
                    answer = (answer + states[before] * starts) % modulo;
                }
            }
        }

        states = later;
        shift = shift * 10 % divisor;
    }

    cout << answer % modulo << '\n';
}
