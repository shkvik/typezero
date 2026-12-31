#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

vector<int64_t> powersOf(int64_t base, int64_t size) {
    vector<int64_t> powers = {1};

    for (int64_t index = 0; index < size; index++) {
        powers.push_back(powers[index] * base % modulo);
    }

    return powers;
}

int main() {
    int64_t vertices, length;
    cin >> vertices >> length;
    Factorials factorials(1'000'000, modulo);
    vector<int64_t> weights = powersOf(length, vertices);
    vector<int64_t> forests = powersOf(vertices, vertices);
    int64_t total = 0;
    // The path between the two vertices has so many edges, and the others are a forest on its vertices.
    for (int64_t edges = 1; edges < vertices && edges <= length; edges++) {
        int64_t rest = vertices - edges - 1;
        int64_t path =
            factorials.arrange(vertices - 2, edges - 1) * factorials.choose(length - 1, edges - 1) % modulo;
        int64_t trees = rest == 0 ? 1 : (edges + 1) * forests[rest - 1] % modulo;
        total = (total + path * weights[rest] % modulo * trees) % modulo;
    }

    cout << total << '\n';
}
