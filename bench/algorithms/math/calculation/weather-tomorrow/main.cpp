#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> days = readInts(size);
    int64_t step = days[1] - days[0];

    for (int64_t index = 1; index < size; index++) {
        if (days[index] - days[index - 1] != step) {
            cout << days.back() << '\n';

            return 0;
        }
    }

    cout << days.back() + step << '\n';
}
