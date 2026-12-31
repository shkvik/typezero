#include "../../../shared/shared.hpp"

using namespace std;

bool isFree(int64_t branch, int64_t taken) {
    for (int64_t factor = 2; factor <= taken && factor * factor <= branch; factor++) {
        if (branch % factor == 0) {
            return false;
        }
    }

    return true;
}

int main() {
    int64_t taken, branch;
    cin >> taken >> branch;

    while (branch > taken && !isFree(branch, taken)) {
        branch--;
    }

    cout << (branch > taken ? branch : -1) << '\n';
}
