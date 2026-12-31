#include "../../../shared/shared.hpp"

using namespace std;

int64_t ships(int64_t a, int64_t b) {
    return b == 0 ? 0 : a / b + ships(b, a % b);
}

int main() {
    int64_t a, b;
    cin >> a >> b;
    cout << ships(a, b) << '\n';
}
