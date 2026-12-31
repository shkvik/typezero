#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'853;

int main() {
    int64_t ups, downs;
    cin >> ups >> downs;
    Factorials factorials(ups + downs, modulo);
    int64_t total = 0;

    for (int64_t level = 1; level <= ups; level++) {
        total += factorials.choose(ups + downs, max(ups, downs + level));
    }

    cout << total % modulo << '\n';
}
