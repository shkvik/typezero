#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    constexpr array<int64_t, 10> good = {2, 7, 2, 3, 3, 4, 2, 5, 1, 2};
    string digits;
    cin >> digits;
    int64_t product = 1;

    for (char digit : digits) {
        product *= good[digit - '0'];
    }

    cout << product << '\n';
}
