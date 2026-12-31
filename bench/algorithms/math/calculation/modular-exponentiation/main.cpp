#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t exponent, number;
    cin >> exponent >> number;
    cout << (exponent > 30 ? number : number & ((1LL << exponent) - 1)) << '\n';
}
