#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, step;
    cin >> size >> step;
    vector<int64_t> tabs = readInts(size);
    int64_t most = 0;

    for (int64_t start = 0; start < step; start++) {
        int64_t sum = 0;

        for (int64_t index = 0; index < size; index++) {
            sum += index % step == start ? 0 : tabs[index];
        }

        most = max(most, abs(sum));
    }

    cout << most << '\n';
}
