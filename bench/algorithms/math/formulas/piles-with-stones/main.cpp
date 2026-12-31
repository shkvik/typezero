#include "../../../shared/shared.hpp"

using namespace std;

int64_t total(int64_t size) {
    vector<int64_t> stones = readInts(size);

    return accumulate(stones.begin(), stones.end(), 0LL);
}

int main() {
    int64_t size;
    cin >> size;
    int64_t before = total(size);
    cout << (before >= total(size) ? "Yes" : "No") << '\n';
}
