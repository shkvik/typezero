#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t count;
    cin >> count;
    vector<int64_t> balls = readInts(count);
    unordered_set<int64_t> sizes(balls.begin(), balls.end());
    bool isPossible = ranges::any_of(
        sizes, [&](int64_t size) { return sizes.contains(size + 1) && sizes.contains(size + 2); });
    cout << (isPossible ? "YES" : "NO") << '\n';
}
