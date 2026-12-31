#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t goal;
    cin >> goal;
    goal = abs(goal);
    int64_t place = 0;
    int64_t jumps = 0;

    while (place < goal || (place - goal) % 2 != 0) {
        jumps++;
        place += jumps;
    }

    cout << jumps << '\n';
}
