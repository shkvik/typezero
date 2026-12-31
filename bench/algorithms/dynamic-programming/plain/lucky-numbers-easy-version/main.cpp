#include "../../../shared/shared.hpp"

using namespace std;

// The fortune of the last number, which gets all the rest.
int64_t fortune(int64_t value, const vector<int64_t>& prices) {
    int64_t total = 0;

    for (int64_t price : prices) {
        total += value % 10 % 3 == 0 ? value % 10 / 3 * price : 0;
        value /= 10;
    }

    return total;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> prices = readInts(6);
    int64_t queries, sum;
    cin >> queries >> sum;
    vector<int64_t> best(sum + 1, INT64_MIN / 4);
    best[0] = 0;
    int64_t weight = 3;

    for (int64_t price : prices) {
        int64_t rest = min(3 * (size - 1), sum / weight);

        for (int64_t taken = 1; rest > 0; taken *= 2) {
            int64_t items = min(taken, rest);

            for (int64_t place = sum; place >= items * weight; place--) {
                best[place] = max(best[place], best[place - items * weight] + items * price);
            }

            rest -= items;
        }

        weight *= 10;
    }

    int64_t most = 0;

    for (int64_t place = 0; place <= sum; place++) {
        most = max(most, best[place] + fortune(sum - place, prices));
    }

    cout << most << '\n';
}
