#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// For each number of visits a matrix from one set of the last planets to another.
struct Paths {
    int64_t depth;
    int64_t masks;
    vector<int64_t> cells;

    Paths(int64_t depth, int64_t masks) : depth(depth), masks(masks), cells(depth * masks * masks) {}

    int64_t* row(int64_t visits, int64_t from) {
        return &cells[(visits * masks + from) * masks];
    }

    const int64_t* row(int64_t visits, int64_t from) const {
        return &cells[(visits * masks + from) * masks];
    }

    Paths operator*(const Paths& other) const {
        Paths result(depth, masks);

        for (int64_t first = 0; first < depth; first++) {
            for (int64_t from = 0; from < masks; from++) {
                for (int64_t middle = 0; middle < masks; middle++) {
                    int64_t value = row(first, from)[middle];

                    for (int64_t second = 0; value != 0 && first + second < depth; second++) {
                        int64_t* goal = result.row(first + second, from);
                        const int64_t* line = other.row(second, middle);

                        for (int64_t column = 0; column < masks; column++) {
                            goal[column] = (goal[column] + value * line[column]) % modulo;
                        }
                    }
                }
            }
        }

        return result;
    }
};

int main() {
    int64_t planets, visits, reach;
    cin >> planets >> visits >> reach;
    int64_t masks = 1 << reach;
    Paths square(visits + 1, masks);
    Paths result(visits + 1, masks);

    for (int64_t mask = 0; mask < masks; mask++) {
        int64_t moved = mask << 1 & (masks - 1);
        result.row(0, mask)[mask] = 1;
        square.row(0, mask)[moved]++;
        square.row(1, mask)[moved | 1] += popcount(uint64_t(mask)) + 1;
    }

    for (int64_t rest = planets; rest > 0; rest /= 2) {
        if (rest % 2 == 1) {
            result = result * square;
        }

        square = square * square;
    }

    const int64_t* last = result.row(visits, 0);
    cout << accumulate(last, last + masks, int64_t(0)) % modulo << '\n';
}
