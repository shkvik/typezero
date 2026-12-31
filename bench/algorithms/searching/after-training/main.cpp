#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t balls, baskets;
    cin >> balls >> baskets;
    vector<int64_t> order(baskets);
    iota(order.begin(), order.end(), 1);
    auto distance = [&](int64_t basket) {
        return abs(baskets + 1 - 2 * basket);
    };

    stable_sort(order.begin(), order.end(),
                [&](int64_t one, int64_t other) { return distance(one) < distance(other); });
    for (int64_t ball = 0; ball < balls; ball++) {
        cout << order[ball % baskets] << '\n';
    }
}
