#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> intervals = readInts(3);
    ranges::sort(intervals);
    bool isPossible = intervals[0] == 1 || (intervals[0] == 2 && intervals[1] == 2) ||
                      intervals == vector<int64_t>{3, 3, 3} || intervals == vector<int64_t>{2, 4, 4};
    cout << (isPossible ? "YES" : "NO") << '\n';
}
