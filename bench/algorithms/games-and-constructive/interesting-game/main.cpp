#include "../../shared/shared.hpp"

using namespace std;

// The least number of piles that the first player can split the stones into to win, or -1.
int64_t winningSplit(int64_t stones) {
    vector<int64_t> prefixes = {0};

    for (int64_t pile = 1; pile <= stones; pile++) {
        set<int64_t> reached;

        for (int64_t parts = 2; parts * (parts + 1) / 2 <= pile; parts++) {
            int64_t rest = pile - parts * (parts - 1) / 2;

            if (rest % parts != 0) {
                continue;
            }

            int64_t nimber = prefixes[rest / parts + parts - 1] ^ prefixes[rest / parts - 1];

            if (pile == stones && nimber == 0) {
                return parts;
            }

            reached.insert(nimber);
        }

        int64_t value = 0;

        while (reached.contains(value)) {
            value++;
        }

        prefixes.push_back(prefixes.back() ^ value);
    }

    return -1;
}

int main() {
    int64_t stones;
    cin >> stones;
    cout << winningSplit(stones) << '\n';
}
