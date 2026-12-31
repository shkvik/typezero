#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    int64_t first = ranges::find(numbers, 1) - numbers.begin();
    int64_t last = ranges::find(numbers, size) - numbers.begin();
    cout << max({first, last, size - 1 - first, size - 1 - last}) << '\n';
}
