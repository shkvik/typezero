#include "../../../shared/shared.hpp"

using namespace std;

// The sum of the reached places for all the limits up to the last, when all the multiples of the step are
// reached.
int64_t sumTo(int64_t last, int64_t step) {
    int64_t blocks = (last + 1) / step;
    int64_t rest = (last + 1) % step;

    return step * blocks * (blocks + 1) / 2 + rest * (blocks + 1);
}

int main() {
    int64_t most, a, b;
    cin >> most >> a >> b;
    int64_t step = gcd(a, b);
    int64_t width = min(most, a + b);
    vector<bool> seen(width + 1);
    int64_t reached = 1;
    int64_t total = 1;
    seen[0] = true;

    for (int64_t limit = 1; limit <= width; limit++) {
        if (limit >= a && seen[limit - a] && !seen[limit]) {
            vector<int64_t> stack = {limit};
            seen[limit] = true;

            while (!stack.empty()) {
                int64_t place = stack.back();
                stack.pop_back();
                reached++;

                for (int64_t later : {place - b, place + a}) {
                    if (later >= 0 && later <= limit && !seen[later]) {
                        seen[later] = true;
                        stack.push_back(later);
                    }
                }
            }
        }

        total += reached;
    }

    cout << total + sumTo(most, step) - sumTo(width, step) << '\n';
}
