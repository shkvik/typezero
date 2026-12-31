#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    map<int64_t, int64_t> counts;
    int64_t most = 0;

    for (int64_t coin : readInts(size)) {
        most = max(most, ++counts[coin]);
    }

    cout << most << '\n';
}
