#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, people;
    cin >> size >> people;
    vector<int64_t> benches = readInts(size);
    int64_t most = ranges::max(benches);
    int64_t sum = sumOf(benches) + people;
    cout << max(most, (sum + size - 1) / size) << ' ' << most + people << '\n';
}
