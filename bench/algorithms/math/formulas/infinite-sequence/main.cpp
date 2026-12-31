#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, wanted, step;
    cin >> first >> wanted >> step;
    int64_t gap = wanted - first;
    bool isMember = step == 0 ? gap == 0 : gap % step == 0 && gap / step >= 0;
    cout << (isMember ? "YES" : "NO") << '\n';
}
