#include "../../../shared/shared.hpp"

using namespace std;

int64_t smallestStep(const vector<int64_t>& values) {
    if (values.size() == 1) {
        return 0;
    }

    int64_t gap = values[1] - values[0];

    if (values.size() == 2) {
        return gap % 2 == 0 ? gap / 2 : gap;
    }

    return values.size() == 3 && values[2] - values[1] == gap ? gap : -1;
}

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> values = readInts(size);
    set<int64_t> different(values.begin(), values.end());
    cout << smallestStep({different.begin(), different.end()}) << '\n';
}
