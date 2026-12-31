#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t students, size;
    cin >> students >> size;
    vector<int64_t> puzzles = readInts(size);
    sort(puzzles.begin(), puzzles.end());
    int64_t best = INT64_MAX;

    for (int64_t start = 0; start + students <= size; start++) {
        best = min(best, puzzles[start + students - 1] - puzzles[start]);
    }

    cout << best << '\n';
}
