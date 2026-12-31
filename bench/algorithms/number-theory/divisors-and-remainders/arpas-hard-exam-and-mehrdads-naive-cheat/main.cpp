#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t exponent;
    cin >> exponent;
    cout << (exponent == 0 ? '1' : "6842"[exponent % 4]) << '\n';
}
