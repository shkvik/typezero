#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, least, most, gap;
    cin >> size >> least >> most >> gap;
    vector<int64_t> problems = readInts(size);
    int64_t ways = 0;

    for (int mask = 1; mask < 1 << size; mask++) {
        int64_t sum = 0;
        int64_t easiest = INT64_MAX;
        int64_t hardest = 0;

        for (int64_t index = 0; index < size; index++) {
            if ((mask >> index & 1) == 1) {
                sum += problems[index];
                easiest = min(easiest, problems[index]);
                hardest = max(hardest, problems[index]);
            }
        }

        ways += sum >= least && sum <= most && hardest - easiest >= gap ? 1 : 0;
    }

    cout << ways << '\n';
}
