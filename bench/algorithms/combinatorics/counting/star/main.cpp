#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t number;
    cin >> number;
    cout << 6 * number * (number - 1) + 1 << '\n';
}
