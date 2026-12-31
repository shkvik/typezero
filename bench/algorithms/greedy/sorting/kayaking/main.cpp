#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> weights = readInts(2 * size);
    sort(weights.begin(), weights.end());
    int64_t best = INT64_MAX;

    for (size_t first = 0; first < weights.size(); first++) {
        for (size_t second = first + 1; second < weights.size(); second++) {
            vector<int64_t> paired = weights;
            paired.erase(paired.begin() + second);
            paired.erase(paired.begin() + first);
            int64_t sum = 0;

            for (size_t index = 0; index < paired.size(); index += 2) {
                sum += paired[index + 1] - paired[index];
            }

            best = min(best, sum);
        }
    }

    cout << best << '\n';
}
