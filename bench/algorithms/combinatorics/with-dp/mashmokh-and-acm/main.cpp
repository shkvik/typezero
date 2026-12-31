#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t most, length;
    cin >> most >> length;
    vector<int64_t> ways(most + 1, 1);

    for (int64_t step = 1; step < length; step++) {
        vector<int64_t> later(most + 1);

        for (int64_t number = 1; number <= most; number++) {
            for (int64_t multiple = number; multiple <= most; multiple += number) {
                later[multiple] = (later[multiple] + ways[number]) % modulo;
            }
        }

        ways = later;
    }

    cout << (sumOf(ways) - ways[0]) % modulo << '\n';
}
