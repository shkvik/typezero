#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int64_t overAfter(int64_t bit, int64_t limit, int64_t before) {
    return bit == limit ? before : (bit > limit ? 1 : 0);
}

int main() {
    int64_t vectors, side;
    cin >> vectors >> side;
    // The sums of each set of vectors: to the right, to the left, up and down.
    vector<array<int64_t, 4>> sums = {{}};

    for (int64_t index = 0; index < vectors; index++) {
        int64_t x, y;
        cin >> x >> y;
        size_t known = sums.size();

        for (size_t mask = 0; mask < known; mask++) {
            auto [r, l, u, w] = sums[mask];
            sums.push_back({r + max<int64_t>(0, x), l + max<int64_t>(0, -x), u + max<int64_t>(0, y),
                            w + max<int64_t>(0, -y)});
        }
    }

    array<int64_t, 4> all = sums.back();
    int64_t b = all[1] + 1;
    int64_t c = all[2] + 1;
    int64_t d = all[3] + 1;
    vector<int64_t> ways((all[0] + 1) * b * c * d * 4);
    ways[0] = 1;

    for (int place = 0; place < 30; place++) {
        int64_t limit = side >> place & 1;
        vector<int64_t> later(ways.size());

        for (int64_t cell = 0; cell < ssize(ways); cell++) {
            if (ways[cell] == 0) {
                continue;
            }

            for (const array<int64_t, 4>& sum : sums) {
                int64_t r = cell / 4 / d / c / b + sum[0];
                int64_t l = cell / 4 / d / c % b + sum[1];
                int64_t u = cell / 4 / d % c + sum[2];
                int64_t w = cell / 4 % d + sum[3];

                if (r % 2 != l % 2 || u % 2 != w % 2) {
                    continue;
                }

                int64_t wide = overAfter(r % 2, limit, cell % 4 / 2);
                int64_t high = overAfter(u % 2, limit, cell % 2);
                int64_t& goal = later[(((r / 2 * b + l / 2) * c + u / 2) * d + w / 2) * 4 + wide * 2 + high];
                goal = (goal + ways[cell]) % modulo;
            }
        }

        ways = later;
    }

    cout << (ways[0] + modulo - 1) % modulo << '\n';
}
