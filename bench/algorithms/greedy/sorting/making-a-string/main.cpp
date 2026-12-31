#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> limits = readInts(size);
    sort(limits.rbegin(), limits.rend());
    int64_t length = 0;
    int64_t last = INT64_MAX;

    for (int64_t limit : limits) {
        last = max<int64_t>(0, min(limit, last - 1));
        length += last;
    }

    cout << length << '\n';
}
