#include "../../shared/shared.hpp"

using namespace std;

int main() {
    vector<int64_t> bags = readInts(4);
    int64_t total = accumulate(bags.begin(), bags.end(), 0LL);
    bool canShare = false;

    for (int mask = 0; mask < 16; mask++) {
        int64_t part = 0;

        for (int index = 0; index < 4; index++) {
            part += (mask >> index & 1) * bags[index];
        }

        canShare |= 2 * part == total;
    }

    cout << (canShare ? "YES" : "NO") << '\n';
}
