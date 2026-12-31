#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t a, b, c, d;
    cin >> a >> b >> c >> d;
    cout << (((a ^ b) & (c | d)) ^ ((b & c) | (a ^ d))) << '\n';
}
