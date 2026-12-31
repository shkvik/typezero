#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;
constexpr int64_t half = 500'000'004;

// Trees of a size with such a largest matching; if the root is covered, it is in all of them.
struct Part {
    int64_t size;
    int64_t matching;
    bool isCovered;
    int64_t ways;
};

struct Trees {
    Factorials factorials;
    vector<vector<int64_t>> open;
    vector<vector<int64_t>> covered;

    vector<Part> parts(int64_t size) const {
        vector<Part> result;

        for (int64_t matching = 0; matching <= size / 2; matching++) {
            if (open[size][matching] > 0) {
                result.push_back({size, matching, false, open[size][matching]});
            }
            if (covered[size][matching] > 0) {
                result.push_back({size, matching, true, covered[size][matching]});
            }
        }

        return result;
    }

    // Puts two trees under a new root.
    void include(int64_t size, const Part& first, const Part& second, int64_t share) {
        int64_t matching = first.matching + second.matching;
        int64_t ways = first.ways * second.ways % modulo * share % modulo;
        int64_t own = ways * factorials.choose(size - 1, first.size) % modulo * size % modulo;
        int64_t& cell =
            first.isCovered && second.isCovered ? open[size][matching] : covered[size][matching + 1];
        cell = (cell + own) % modulo;
    }
};

int main() {
    int64_t vertices, wanted;
    cin >> vertices >> wanted;
    vector<vector<int64_t>> table(vertices + 1, vector<int64_t>(vertices + 1));
    Trees trees{Factorials(vertices, modulo), table, table};
    trees.open[1][0] = 1;

    for (int64_t size = 2; size <= vertices; size++) {
        for (const Part& part : trees.parts(size - 1)) {
            trees.include(size, part, {0, 0, true, 1}, 1);
        }

        for (int64_t first = 1; first < size - 1; first++) {
            vector<Part> others = trees.parts(size - 1 - first);

            for (const Part& part : trees.parts(first)) {
                for (const Part& other : others) {
                    trees.include(size, part, other, half);
                }
            }
        }
    }

    int64_t total = wanted > vertices ? 0 : trees.open[vertices][wanted] + trees.covered[vertices][wanted];
    cout << total % modulo * power(vertices, modulo - 2, modulo) % modulo << '\n';
}
