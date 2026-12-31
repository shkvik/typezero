#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, needed;
    cin >> left >> needed;
    int64_t hours = 0;

    while (left >= needed) {
        hours += needed;
        left -= needed - 1;
    }

    cout << hours + left << '\n';
}
