#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The ways to choose one path in a house of such a height.
int64_t pathsIn(int64_t height) {
    // The ways to choose so many paths that do not touch.
    vector<int64_t> ways = {1, 1};

    for (int64_t level = 2; level <= height; level++) {
        int64_t most = height - level + 2;
        vector<int64_t> both(most + 1);

        for (int64_t first = 0; first < ssize(ways); first++) {
            for (int64_t second = 0; second < ssize(ways) && first + second <= most; second++) {
                both[first + second] += ways[first] * ways[second] % modulo;
            }
        }

        vector<int64_t> later(most + 2);

        for (int64_t size = 0; size <= most; size++) {
            int64_t pairs = both[size] % modulo;
            later[size] += pairs * (2 * size + 1);
            later[size + 1] += pairs;

            if (size > 0) {
                later[size - 1] += pairs * (size * (size - 1) % modulo);
            }
        }

        later.pop_back();

        for (int64_t& value : later) {
            value %= modulo;
        }

        ways = later;
    }

    return ways[1];
}

int main() {
    int64_t height;
    cin >> height;
    cout << pathsIn(height) << '\n';
}
