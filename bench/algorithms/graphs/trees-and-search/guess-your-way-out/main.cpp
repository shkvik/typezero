#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t height, target;
    cin >> height >> target;
    int64_t visited = 0;
    int64_t direction = 0;

    for (int64_t level = height; level > 0; level--) {
        if (((target - 1) >> (level - 1) & 1) == direction) {
            visited++;
            direction = 1 - direction;
        } else {
            visited += int64_t(1) << level;
        }
    }

    cout << visited << '\n';
}
