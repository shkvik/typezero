#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t vertices, weights;
    cin >> vertices >> weights;
    Factorials factorials(vertices, modulo);
    // The ways to link so many vertices with the first one by the weights that were seen.
    vector<int64_t> ways(vertices);
    ways[0] = 1;

    for (int64_t weight = 1; weight <= weights; weight++) {
        vector<int64_t> powers = {1};

        for (int64_t index = 0; index < vertices * vertices; index++) {
            powers.push_back(powers[index] * (weights - weight + 1) % modulo);
        }

        vector<int64_t> later(vertices);

        for (int64_t done = 0; done < vertices; done++) {
            for (int64_t added = 0; done + added < vertices; added++) {
                int64_t edges = done * added + added * (added - 1) / 2;
                int64_t own = ways[done] * factorials.choose(done + added, added) % modulo;
                later[done + added] = (later[done + added] + own * powers[edges]) % modulo;
            }
        }

        ways = later;
    }

    cout << ways[vertices - 1] << '\n';
}
