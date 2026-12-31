#include "../../../shared/shared.hpp"

using namespace std;

constexpr int64_t modulo = 998'244'353;

int main() {
    int64_t length, notes;
    cin >> length >> notes;
    Factorials factorials(length, modulo);
    vector<int64_t> sums = {0, 1};
    int64_t songs = 1;

    for (int64_t signs = 1; signs < length; signs++) {
        int64_t parts = (sums[signs] - sums[max<int64_t>(0, signs - notes + 1)] + modulo) % modulo;
        sums.push_back((sums[signs] + parts) % modulo);
        songs += 2 * (factorials.choose(length - 1, signs) * parts % modulo);
    }

    cout << songs % modulo << '\n';
}
