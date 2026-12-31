#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    uint64_t low, high;
    cin >> low >> high;
    cout << (uint64_t(1) << bit_width(low ^ high)) - 1 << '\n';
}
