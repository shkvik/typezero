#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

// The ways to choose two of the trees, maybe the same.
int64_t pairs(int64_t trees) {
    return trees * (trees + 1) % modulo * ((modulo + 1) / 2) % modulo;
}

int64_t triples(int64_t trees) {
    return trees * (trees + 1) % modulo * (trees + 2) % modulo * power(6, modulo - 2, modulo) % modulo;
}

int main() {
    int64_t depth;
    cin >> depth;
    // The trees of each depth where a vertex has at most two children, and their sums.
    vector<int64_t> trees = {1};
    vector<int64_t> sums = {0, 1};

    for (int64_t level = 1; level <= depth; level++) {
        int64_t last = trees[level - 1];
        int64_t own = (last + last * sums[level - 1] + pairs(last)) % modulo;
        trees.push_back(own);
        sums.push_back((sums[level] + own) % modulo);
    }

    int64_t last = trees[depth - 1];
    int64_t small = sums[depth - 1];
    int64_t three = (triples(last) + pairs(last) * small + last * pairs(small)) % modulo;
    int64_t answer = 2 * (trees[depth] + three) - 1;

    for (int64_t level = 1; level < depth; level++) {
        int64_t split = (trees[level] - trees[level - 1] + modulo) % modulo;
        int64_t other = (trees[depth - 1 - level] - 1 + modulo) % modulo;
        answer = (answer + split * other) % modulo;
    }

    cout << answer % modulo << '\n';
}
