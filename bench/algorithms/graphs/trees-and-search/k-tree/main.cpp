#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The paths of such a weight where no edge is heavier than the limit.
int64_t paths(int64_t weight, int64_t most) {
    vector<int64_t> ways = {1};

    for (int64_t sum = 1; sum <= weight; sum++) {
        ways.push_back(accumulate(ways.begin() + max<int64_t>(0, sum - most), ways.end(), int64_t(0)) %
                       modulo);
    }

    return ways[weight];
}

int main() {
    int64_t weight, children, needed;
    cin >> weight >> children >> needed;
    cout << (paths(weight, children) - paths(weight, needed - 1) + modulo) % modulo << '\n';
}
