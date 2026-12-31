#include "../../shared/shared.hpp"

using namespace std;

bool isEnough(int64_t candies, int64_t portion) {
    int64_t eaten = 0;

    for (int64_t left = candies; left > 0; left -= left / 10) {
        int64_t own = min(portion, left);
        eaten += own;
        left -= own;
    }

    return eaten >= candies - eaten;
}

int main() {
    int64_t candies;
    cin >> candies;
    int64_t low = 0;
    int64_t high = candies;

    while (high - low > 1) {
        int64_t middle = low + (high - low) / 2;
        (isEnough(candies, middle) ? high : low) = middle;
    }

    cout << high << '\n';
}
