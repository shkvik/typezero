#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    sort(numbers.begin(), numbers.end());
    swap(numbers.front(), numbers.back());

    for (int64_t number : numbers) {
        cout << number << ' ';
    }
}
