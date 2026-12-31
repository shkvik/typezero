#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size;
    cin >> size;
    vector<int64_t> piles = readInts(size);
    cout << (ranges::count(piles, ranges::min(piles)) > size / 2 ? "Bob" : "Alice") << '\n';
}
