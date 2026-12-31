#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> cells = readInts(size);
    int64_t best = 0;

    for (int64_t from = 0; from < size; from++) {
        for (int64_t to = from; to < size; to++) {
            int64_t ones = 0;

            for (int64_t index = 0; index < size; index++) {
                ones += (cells[index] == 1) != (index >= from && index <= to) ? 1 : 0;
            }

            best = max(best, ones);
        }
    }

    cout << best << '\n';
}
