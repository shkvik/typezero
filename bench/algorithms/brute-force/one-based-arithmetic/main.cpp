#include "../../shared/shared.hpp"

using namespace std;

int64_t fewestOnes(int64_t value, int64_t length) {
    if (value == 0 || length == 0) {
        return 0;
    }

    int64_t ones = 0;

    for (int64_t index = 0; index < length; index++) {
        ones = ones * 10 + 1;
    }

    int64_t whole = value / ones * length;
    int64_t rest = value % ones;

    if (rest == 0) {
        return whole;
    }

    return whole + min(fewestOnes(rest, length - 1), length + fewestOnes(ones - rest, length - 1));
}

int main() {
    int64_t value;
    cin >> value;
    cout << fewestOnes(value, 17) << '\n';
}
