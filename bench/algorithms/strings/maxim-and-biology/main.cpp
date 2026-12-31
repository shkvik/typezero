#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    string letters;
    cin >> size >> letters;
    int64_t best = INT64_MAX;

    for (int64_t start = 0; start + 4 <= size; start++) {
        int64_t steps = 0;

        for (int64_t index = 0; index < 4; index++) {
            int64_t distance = abs(letters[start + index] - "ACTG"[index]);
            steps += min(distance, 26 - distance);
        }

        best = min(best, steps);
    }

    cout << best << '\n';
}
