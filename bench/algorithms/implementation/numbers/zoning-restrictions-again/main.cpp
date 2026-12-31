#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t spots, height, limits;
    cin >> spots >> height >> limits;
    vector<int64_t> heights(spots, height);

    for (int64_t limit = 0; limit < limits; limit++) {
        int64_t from, to, most;
        cin >> from >> to >> most;

        for (int64_t spot = from - 1; spot < to; spot++) {
            heights[spot] = min(heights[spot], most);
        }
    }

    int64_t sum = 0;

    for (int64_t own : heights) {
        sum += own * own;
    }

    cout << sum << '\n';
}
