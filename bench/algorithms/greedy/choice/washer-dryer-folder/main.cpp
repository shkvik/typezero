#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t pieces;
    cin >> pieces;
    vector<int64_t> machines = readInts(3);
    vector<int64_t> times = readInts(3);
    vector<int64_t> starts(pieces);

    for (int64_t index = 0; index < pieces; index++) {
        for (int kind = 0; kind < 3; kind++) {
            if (index >= machines[kind]) {
                starts[index] = max(starts[index], starts[index - machines[kind]] + times[kind]);
            }
        }
    }

    cout << starts.back() + sumOf(times) << '\n';
}
