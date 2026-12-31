#include "../../../shared/shared.hpp"

using namespace std;

int64_t operations(int64_t start, int64_t goal) {
    unordered_set<int64_t> seen = {start};
    vector<int64_t> level = {start};

    for (int64_t steps = 0; !level.empty(); steps++) {
        vector<int64_t> later;

        for (int64_t number : level) {
            if (number >= goal) {
                return steps;
            }

            int64_t mask = 0;

            for (int64_t rest = number; rest > 0; rest /= 10) {
                mask |= 1 << (rest % 10);
            }

            for (int64_t digit = 2; digit <= 9; digit++) {
                if ((mask >> digit & 1) == 1 && seen.insert(number * digit).second) {
                    later.push_back(number * digit);
                }
            }
        }

        level = later;
    }

    return -1;
}

int main() {
    int64_t length, start;
    cin >> length >> start;
    int64_t goal = 1;

    for (int64_t index = 1; index < length; index++) {
        goal *= 10;
    }

    cout << operations(start, goal) << '\n';
}
