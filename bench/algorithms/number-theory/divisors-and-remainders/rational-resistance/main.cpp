#include "../../../shared/shared.hpp"

using namespace std;

int64_t resistors(int64_t a, int64_t b) {
    return b == 0 ? 0 : a / b + resistors(b, a % b);
}

int main() {
    int64_t a, b;
    cin >> a >> b;
    cout << resistors(a, b) << '\n';
}
