#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t size, red, blue, redPrice, bluePrice;
    cin >> size >> red >> blue >> redPrice >> bluePrice;
    int64_t lost = size / lcm(red, blue) * min(redPrice, bluePrice);
    cout << size / red * redPrice + size / blue * bluePrice - lost << '\n';
}
