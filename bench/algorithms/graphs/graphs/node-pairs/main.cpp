#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t pairs;
    cin >> pairs;
    vector<int64_t> nodes = {0};

    for (int64_t number = 1; number <= pairs; number++) {
        int64_t best = 2 * number;

        for (int64_t size = 2; size * (size - 1) / 2 <= number; size++) {
            best = min(best, nodes[number - size * (size - 1) / 2] + size);
        }

        nodes.push_back(best);
    }

    int64_t least = nodes[pairs];
    cout << least << ' ' << least * (least - 1) / 2 - pairs << '\n';
}
