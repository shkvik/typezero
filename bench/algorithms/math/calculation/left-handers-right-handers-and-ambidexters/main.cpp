#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left, right, both;
    cin >> left >> right >> both;
    cout << 2 * min(min(left, right) + both, (left + right + both) / 2) << '\n';
}
