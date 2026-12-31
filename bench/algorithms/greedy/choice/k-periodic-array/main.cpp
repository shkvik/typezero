#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, period;
    cin >> size >> period;
    vector<int64_t> values = readInts(size);
    int64_t changes = 0;

    for (int64_t start = 0; start < period; start++) {
        int64_t ones = 0;
        int64_t twos = 0;

        for (int64_t index = start; index < size; index += period) {
            (values[index] == 1 ? ones : twos)++;
        }

        changes += min(ones, twos);
    }

    cout << changes << '\n';
}
