#include "../../../shared/shared.hpp"

using namespace std;

// The ways to choose some of the kinds, maybe the same ones.
int64_t repeated(int64_t kinds, int64_t times, const vector<int64_t>& inverses, int64_t modulo) {
    int64_t ways = 1;

    for (int64_t index = 0; index < times; index++) {
        ways = ways * ((kinds + index) % modulo) % modulo;
        ways = ways * inverses[index + 1] % modulo;
    }

    return ways;
}

int main() {
    int64_t size, degree, modulo;
    cin >> size >> degree >> modulo;

    if (size <= 2) {
        cout << 1 << '\n';

        return 0;
    }

    vector<int64_t> inverses;

    for (int64_t index = 0; index <= degree; index++) {
        inverses.push_back(power(index, modulo - 2, modulo));
    }

    // The trees by the size and the children of the root, when all its subtrees are small enough.
    vector<vector<int64_t>> ways(size + 1, vector<int64_t>(degree + 1));
    ways[1][0] = 1;

    for (int64_t part = 1; part <= (size - 1) / 2; part++) {
        int64_t kinds = part == 1 ? 1 : ways[part][degree - 1];
        vector<int64_t> chosen;

        for (int64_t times = 0; times <= degree; times++) {
            chosen.push_back(repeated(kinds, times, inverses, modulo));
        }

        for (int64_t whole = size; whole > part; whole--) {
            for (int64_t children = degree; children >= 1; children--) {
                int64_t sum = ways[whole][children];

                for (int64_t times = 1; times <= children && times * part < whole; times++) {
                    sum = (sum + ways[whole - times * part][children - times] * chosen[times]) % modulo;
                }

                ways[whole][children] = sum;
            }
        }
    }

    int64_t total = ways[size][degree];

    if (size % 2 == 0) {
        total += repeated(ways[size / 2][degree - 1], 2, inverses, modulo);
    }

    cout << total % modulo << '\n';
}
