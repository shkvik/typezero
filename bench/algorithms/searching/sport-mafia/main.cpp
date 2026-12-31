#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t moves, candies;
    cin >> moves >> candies;
    int64_t added = 1;

    while (added * (added + 1) / 2 - (moves - added) < candies) {
        added++;
    }

    cout << moves - added << '\n';
}
