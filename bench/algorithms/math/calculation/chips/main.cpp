#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t walruses, left;
    cin >> walruses >> left;

    for (int64_t place = 1; left >= place; place = place % walruses + 1) {
        left -= place;
    }

    cout << left << '\n';
}
