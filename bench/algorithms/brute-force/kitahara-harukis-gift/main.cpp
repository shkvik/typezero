#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> apples = readInts(size);
    int64_t small = ranges::count(apples, 100);
    int64_t large = size - small;
    cout << (small % 2 == 0 && (large % 2 == 0 || small > 0) ? "YES" : "NO") << '\n';
}
