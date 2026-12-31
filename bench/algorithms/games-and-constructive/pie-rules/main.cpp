#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> pie = readInts(size);
    int64_t sum = 0;
    int64_t decider = 0;

    for (int64_t index = size - 1; index >= 0; index--) {
        decider = max(decider, pie[index] + sum - decider);
        sum += pie[index];
    }

    cout << sum - decider << ' ' << decider << '\n';
}
