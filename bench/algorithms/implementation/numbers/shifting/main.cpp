#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers(2 * size);
    iota(numbers.begin(), numbers.end(), 1);

    for (int64_t step = 2; step <= size; step++) {
        int64_t start = step - 2;
        int64_t last = numbers[start];

        for (int64_t place = start + step; place < start + size; place += step) {
            swap(numbers[place], last);
        }

        numbers[start + size] = last;
    }

    for (int64_t index = size - 1; index < 2 * size - 1; index++) {
        cout << numbers[index] << ' ';
    }
}
