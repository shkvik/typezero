#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> sticks = readInts(4);
    ranges::sort(sticks);
    int64_t best = max(sticks[0] + sticks[1] - sticks[2], sticks[1] + sticks[2] - sticks[3]);
    cout << (best > 0 ? "TRIANGLE" : best == 0 ? "SEGMENT" : "IMPOSSIBLE") << '\n';
}
