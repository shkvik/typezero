#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t even, odd;
    cin >> even >> odd;
    cout << (abs(even - odd) <= 1 && even + odd > 0 ? "YES" : "NO") << '\n';
}
