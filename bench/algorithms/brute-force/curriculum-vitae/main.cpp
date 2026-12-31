#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> games = readInts(size);
    int64_t best = 0;

    for (auto split = games.begin(); split <= games.end(); split++) {
        best = max<int64_t>(best, count(games.begin(), split, 0) + count(split, games.end(), 1));
    }

    cout << best << '\n';
}
