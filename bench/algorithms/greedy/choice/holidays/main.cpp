#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t days;
    cin >> days;
    int64_t weeks = days / 7;
    int64_t rest = days % 7;
    cout << 2 * weeks + max<int64_t>(0, rest - 5) << ' ' << 2 * weeks + min<int64_t>(2, rest) << '\n';
}
