#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    uint64_t candies, taken;
    cin >> candies >> taken;
    cout << (taken == 1 ? candies : (bit_floor(candies) << 1) - 1) << '\n';
}
