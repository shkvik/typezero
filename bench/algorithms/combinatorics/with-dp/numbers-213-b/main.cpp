#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t most;
    cin >> most;
    vector<int64_t> needed = readInts(10);
    Factorials factorials(most, modulo);
    vector<int64_t> ways(most + 1);
    ways[0] = 1;

    for (int digit = 9; digit >= 0; digit--) {
        vector<int64_t> later(most + 1);

        for (int64_t length = 0; length <= most; length++) {
            // A nought can not be the first digit.
            int64_t places = digit == 0 ? length - 1 : length;

            for (int64_t own = needed[digit]; own <= length; own++) {
                later[length] =
                    (later[length] + ways[length - own] * factorials.choose(places, own)) % modulo;
            }
        }

        ways = later;
    }

    cout << (sumOf(ways) - ways[0]) % modulo << '\n';
}
