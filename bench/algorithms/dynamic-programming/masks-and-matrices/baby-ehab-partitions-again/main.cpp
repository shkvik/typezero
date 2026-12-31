#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    int64_t sum = sumOf(numbers);
    vector<bool> reached(sum + 1);
    reached[0] = true;

    for (int64_t value : numbers) {
        for (int64_t total = sum; total >= value; total--) {
            reached[total] = reached[total] || reached[total - value];
        }
    }
    if (sum % 2 == 1 || !reached[sum / 2]) {
        cout << "0\n";

        return 0;
    }

    auto lowest = ranges::min_element(numbers, {}, [](int64_t value) { return value & -value; });
    cout << "1\n" << lowest - numbers.begin() + 1 << '\n';
}
