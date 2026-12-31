#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    int64_t height = 0;
    int64_t level = 1;

    while (left >= level) {
        left -= level;
        height++;
        level += height + 1;
    }

    cout << height << '\n';
}
