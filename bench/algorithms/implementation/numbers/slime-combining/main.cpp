#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t slimes;
    cin >> slimes;

    for (int bit = 20; bit >= 0; bit--) {
        if ((slimes >> bit & 1) == 1) {
            cout << bit + 1 << ' ';
        }
    }
}
