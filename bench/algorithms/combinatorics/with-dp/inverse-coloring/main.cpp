#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The lines where no run of a color is longer than the given one, for the first color fixed.
int64_t upTo(int64_t size, int64_t most) {
    vector<int64_t> ways = {1};

    for (int64_t length = 1; length <= size; length++) {
        ways.push_back(accumulate(ways.end() - min(most, length), ways.end(), int64_t(0)) % modulo);
    }

    return ways[size];
}

int main() {
    int64_t size, limit;
    cin >> size >> limit;
    vector<int64_t> lines = {0};
    int64_t before = 0;

    for (int64_t most = 1; most <= size; most++) {
        int64_t own = upTo(size, most);
        lines.push_back((own - before + modulo) % modulo);
        before = own;
    }

    int64_t total = 0;

    for (int64_t row = 1; row <= size; row++) {
        for (int64_t column = 1; column <= size && row * column < limit; column++) {
            total = (total + lines[row] * lines[column]) % modulo;
        }
    }

    cout << 2 * total % modulo << '\n';
}
