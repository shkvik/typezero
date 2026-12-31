#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

int main() {
    int64_t zeros, ones, wanted;
    cin >> zeros >> ones >> wanted;

    if (ones == 0) {
        cout << ((zeros - 1) % 2 == wanted ? 1 : 0) << '\n';

        return 0;
    }

    Factorials factorials(zeros + ones, modulo);
    int64_t found = 0;

    for (int64_t leading = 0; leading <= zeros; leading++) {
        int64_t rest = zeros - leading + ones - 1;

        if ((leading + (rest == 0 ? 1 : 0)) % 2 == wanted) {
            found += factorials.choose(rest, ones - 1);
        }
    }

    cout << found % modulo << '\n';
}
