#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, white, black;
    cin >> size >> white >> black;
    vector<int64_t> suits = readInts(size);
    int64_t cost = 0;
    bool isPossible = true;

    for (int64_t left = 0; 2 * left < size; left++) {
        int64_t right = size - 1 - left;
        int64_t one = suits[left];
        int64_t other = suits[right];

        if (one != 2 && other != 2) {
            isPossible &= one == other;
        } else if (one == 2 && other == 2) {
            cost += min(white, black) * (left == right ? 1 : 2);
        } else {
            cost += min(one, other) == 0 ? white : black;
        }
    }

    cout << (isPossible ? cost : -1) << '\n';
}
