#include "../../shared/shared.hpp"

using namespace std;

int64_t lit(const array<int64_t, 4>& walls, int64_t time) {
    int64_t count = 2 * time * (time + 1) + 1;

    for (int index = 0; index < 4; index++) {
        int64_t over = max<int64_t>(0, time - walls[index]);
        int64_t corner = max<int64_t>(0, time - walls[index] - walls[(index + 1) % 4] - 1);
        count += corner * (corner + 1) / 2 - over * over;
    }

    return count;
}

int main() {
    int64_t size, x, y, wanted;
    cin >> size >> x >> y >> wanted;
    array<int64_t, 4> walls = {x - 1, size - y, size - x, y - 1};
    int64_t low = -1;
    int64_t high = 100'000;

    while (high - low > 1) {
        int64_t middle = (low + high) / 2;
        (lit(walls, middle) >= wanted ? high : low) = middle;
    }

    cout << high << '\n';
}
