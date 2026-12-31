#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> numbers = readInts(size);
    sort(numbers.begin(), numbers.end());
    vector<int64_t> least;

    for (int64_t number : numbers) {
        if (ranges::none_of(least, [&](int64_t first) { return number % first == 0; })) {
            least.push_back(number);
        }
    }

    cout << least.size() << '\n';
}
