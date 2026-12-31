#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<vector<int64_t>> lengths(size);

    for (vector<int64_t>& line : lengths) {
        line = readInts(size);
    }

    for (int64_t middle = 0; middle < size; middle++) {
        for (int64_t from = 0; from < size; from++) {
            for (int64_t to = 0; to < size; to++) {
                lengths[from][to] = min(lengths[from][to], lengths[from][middle] + lengths[middle][to]);
            }
        }
    }

    int64_t longest = 0;

    for (const vector<int64_t>& line : lengths) {
        longest = max(longest, ranges::max(line));
    }

    cout << longest << '\n';
}
