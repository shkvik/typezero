#include "../../../shared/shared.hpp"

using namespace std;

bool isComfortable(int64_t girl, int64_t boy) {
    return boy >= girl - 1 && boy <= 2 * (girl + 1);
}

int main() {
    int64_t girlLeft, girlRight, boyLeft, boyRight;
    cin >> girlLeft >> girlRight >> boyLeft >> boyRight;
    bool isGood = isComfortable(girlLeft, boyRight) || isComfortable(girlRight, boyLeft);
    cout << (isGood ? "YES" : "NO") << '\n';
}
