#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t far = 1'000'000'000'000;

struct Chest {
    const vector<int64_t>& steps;
    const vector<int64_t>& prices;
    vector<int64_t> locks;
    vector<int64_t> goals;

    // Gives out the coins that are left among the keys from this one on.
    void spread(int64_t state, size_t key, int64_t left, int64_t paid) {
        if (left == 0) {
            goals[state] = min(goals[state], paid);

            return;
        }
        if (key == prices.size()) {
            return;
        }

        int64_t room = prices[key] - state / steps[key] % 5;

        for (int64_t own = 0; own <= min(room, left); own++) {
            spread(state + own * steps[key], key + 1, left - own, paid + (own > 0 ? locks[key] : 0));
        }
    }
};

int main() {
    int64_t chests, keys;
    cin >> chests >> keys;
    vector<int64_t> coins = readInts(chests);
    vector<int64_t> prices = readInts(keys);
    vector<int64_t> steps = {1};

    for (int64_t key = 0; key < keys; key++) {
        steps.push_back(steps[key] * 5);
    }

    vector<int64_t> costs(steps[keys], far);
    costs[0] = 0;

    for (int64_t own : coins) {
        Chest chest{steps, prices, readInts(keys), vector<int64_t>(costs.size(), far)};

        for (int64_t state = 0; state < ssize(costs); state++) {
            if (costs[state] < far) {
                chest.spread(state, 0, own, costs[state]);
            }
        }

        costs = chest.goals;
    }

    int64_t best = *min_element(costs.begin(), costs.end());
    cout << (best == far ? -1 : best) << '\n';
}
