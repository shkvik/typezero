#include "../../../shared/shared.hpp"

using namespace std;

int64_t seconds(int64_t start, int64_t goal, int64_t most) {
    vector<int64_t> steps = {0};

    for (int64_t value = goal + 1; value <= start; value++) {
        int64_t least = value - 1;

        for (int64_t divisor = 2; divisor <= most; divisor++) {
            int64_t lower = value - value % divisor;

            if (lower >= goal) {
                least = min(least, lower);
            }
        }

        steps.push_back(steps[least - goal] + 1);
    }

    return steps[start - goal];
}

int main() {
    int64_t from, to, most;
    cin >> from >> to >> most;
    int64_t block = 1;

    for (int64_t divisor = 2; divisor <= most; divisor++) {
        block = lcm(block, divisor);
    }

    int64_t blocks = from / block - to / block;

    if (blocks == 0) {
        cout << ::seconds(from % block, to % block, most) << '\n';

        return 0;
    }

    int64_t middle = (blocks - 1) * ::seconds(block, 0, most);
    cout << ::seconds(from % block, 0, most) + middle + ::seconds(block, to % block, most) << '\n';
}
