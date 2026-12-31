#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    int64_t wanted = ranges::count_if(numbers, [](int64_t number) { return number % 2 == 1; }) == 1 ? 1 : 0;
    auto found = ranges::find_if(numbers, [&](int64_t number) { return number % 2 == wanted; });
    cout << found - numbers.begin() + 1 << '\n';
}
