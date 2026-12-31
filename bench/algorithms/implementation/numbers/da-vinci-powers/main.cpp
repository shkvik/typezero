#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t exponent;
    cin >> exponent;
    int64_t value = 1;

    for (int64_t index = 1; index <= exponent; index++) {
        value = index == 13 ? 8092 : 2 * value;
    }

    cout << value << '\n';
}
