#include "../../shared/shared.hpp"

using namespace std;

int64_t moves(int64_t first, int64_t second, int64_t wanted) {
    int64_t low = min(first, second);
    int64_t high = max(first, second);

    if (high >= wanted) {
        return 0;
    }
    if (high <= 0) {
        return -1;
    }

    int64_t count = low < 0 ? (high - 1 - low) / high : 0;
    low += count * high;

    while (max(low, high) < wanted) {
        if (low < high) {
            low += high;
        } else {
            high += low;
        }

        count++;
    }

    return count;
}

int main() {
    int64_t first, second, wanted;
    cin >> first >> second >> wanted;
    cout << moves(first, second, wanted) << '\n';
}
