#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t vertices;
    cin >> vertices;

    if (vertices % 2 == 1) {
        cout << 0 << '\n';

        return 0;
    }

    Factorials factorials(vertices, modulo);
    vector<int64_t> trees;

    for (int64_t size = 0; size <= vertices; size++) {
        trees.push_back(power(size, size - 1, modulo));
    }

    int64_t total = 0;
    // An edge between the first and the last vertex splits the tree into two parts.
    for (int64_t size = 1; size < vertices; size++) {
        int64_t pairs = trees[size] * trees[vertices - size] % modulo;
        int64_t own = factorials.choose(vertices - 2, size - 1) * pairs % modulo;
        total = (total + (size % 2 == 0 ? own : modulo - own)) % modulo;
    }

    cout << total << '\n';
}
