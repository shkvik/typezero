#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t length, pairs;
    cin >> length >> pairs;
    array<int, 10> near = {};

    for (int64_t pair = 0; pair < pairs; pair++) {
        int first, second;
        cin >> first >> second;
        near[first] |= 1 << second;
        near[second] |= 1 << first;
    }

    // The digits that can not be put next: a smaller one could have been moved before.
    vector<int64_t> ways(1024);
    ways[0] = 1;

    for (int64_t place = 0; place < length; place++) {
        vector<int64_t> later(1024);

        for (int mask = 0; mask < 1024; mask++) {
            for (int digit = 0; digit < 10; digit++) {
                if ((mask >> digit & 1) == 0) {
                    int64_t& goal = later[near[digit] & (((1 << digit) - 1) | mask)];
                    goal = (goal + ways[mask]) % modulo;
                }
            }
        }

        ways = later;
    }

    cout << sumOf(ways) % modulo << '\n';
}
