#include "../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t sticks, taken;
    cin >> sticks >> taken;
    cout << (sticks / taken % 2 == 1 ? "YES" : "NO") << '\n';
}
