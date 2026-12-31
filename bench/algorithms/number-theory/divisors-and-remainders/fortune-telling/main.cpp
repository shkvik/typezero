#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    int64_t total = 0;
    int64_t smallest = INT64_MAX;

    for (int64_t value : readInts(size)) {
        total += value;

        if (value % 2 == 1) {
            smallest = min(smallest, value);
        }
    }

    cout << (total % 2 == 1 ? total : max<int64_t>(0, total - smallest)) << '\n';
}
