#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> heights = readInts(size);
    int64_t first = max_element(heights.begin(), heights.end()) - heights.begin();
    int64_t last = size - 1 - (min_element(heights.rbegin(), heights.rend()) - heights.rbegin());
    cout << first + size - 1 - last - (first > last ? 1 : 0) << '\n';
}
