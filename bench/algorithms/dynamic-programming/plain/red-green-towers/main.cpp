#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t red, green;
    cin >> red >> green;
    int64_t least = min(red, green);
    vector<int64_t> ways(least + 1);
    ways[0] = 1;
    int64_t used = 0;

    for (int64_t level = 1; used + level <= red + green; level++) {
        used += level;

        for (int64_t taken = least; taken >= level; taken--) {
            ways[taken] = (ways[taken] + ways[taken - level]) % modulo;
        }
    }

    int64_t from = max<int64_t>(0, used - max(red, green));
    cout << accumulate(ways.begin() + from, ways.end(), int64_t(0)) % modulo << '\n';
}
