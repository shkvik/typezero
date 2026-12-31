#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, volume;
    cin >> size >> volume;
    vector<int64_t> mugs = readInts(size);
    cout << (sumOf(mugs) - ranges::max(mugs) <= volume ? "YES" : "NO") << '\n';
}
