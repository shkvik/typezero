#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number, divisor;
    cin >> number >> divisor;
    cout << (number / divisor + 1) * divisor << '\n';
}
