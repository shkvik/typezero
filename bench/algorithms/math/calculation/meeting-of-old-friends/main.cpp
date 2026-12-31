#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t l1, r1, l2, r2, k;
    cin >> l1 >> r1 >> l2 >> r2 >> k;
    int64_t from = max(l1, l2);
    int64_t to = min(r1, r2);
    int64_t busy = from <= k && k <= to ? 1 : 0;
    cout << max<int64_t>(0, to - from + 1 - busy) << '\n';
}
