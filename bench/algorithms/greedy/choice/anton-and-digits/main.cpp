#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t twos, threes, fives, sixes;
    cin >> twos >> threes >> fives >> sixes;
    int64_t big = min({twos, fives, sixes});
    int64_t small = min(threes, twos - big);
    cout << big * 256 + small * 32 << '\n';
}
