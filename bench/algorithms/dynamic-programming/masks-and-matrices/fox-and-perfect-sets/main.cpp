#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 1'000'000'007;

// The spaces whose largest number is equal to the start of the limit, and those with a smaller one.
struct Ways {
    int64_t tight = 0;
    int64_t loose = 0;
};

int main() {
    int64_t most;
    cin >> most;
    vector<Ways> ranks = {{1, 0}};

    for (int bit = 29; bit >= 0; bit--) {
        bool isOne = (most >> bit & 1) == 1;
        vector<Ways> later;

        for (size_t order = 0; order <= ranks.size(); order++) {
            Ways same = order < ranks.size() ? ranks[order] : Ways();
            Ways lower = order > 0 ? ranks[order - 1] : Ways();
            int64_t odd = order > 0 ? int64_t(1) << (order - 1) : 0;
            int64_t even = order > 0 ? odd : 1;
            int64_t tight = same.tight * (isOne ? odd : even) + (isOne ? lower.tight : 0);
            int64_t loose = same.loose * (even + odd) + lower.loose + (isOne ? same.tight * even : 0);
            later.push_back({tight % modulo, loose % modulo});
        }

        ranks = later;
    }

    int64_t total = 0;

    for (Ways own : ranks) {
        total += own.tight + own.loose;
    }

    cout << total % modulo << '\n';
}
