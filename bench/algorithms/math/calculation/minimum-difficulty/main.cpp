#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> holds = readInts(size);
    int64_t best = INT64_MAX;

    for (int64_t removed = 1; removed + 1 < size; removed++) {
        vector<int64_t> kept = holds;
        kept.erase(kept.begin() + removed);
        int64_t difficulty = 0;

        for (size_t index = 1; index < kept.size(); index++) {
            difficulty = max(difficulty, kept[index] - kept[index - 1]);
        }

        best = min(best, difficulty);
    }

    cout << best << '\n';
}
