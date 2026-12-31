#include "../../shared/shared.hpp"

using namespace std;

bool isLucky(int64_t score, int64_t place) {
    int64_t value = score / 50 % 475;

    for (int step = 0; step < 25; step++) {
        value = (value * 96 + 42) % 475;

        if (value + 26 == place) {
            return true;
        }
    }

    return false;
}

int main() {
    int64_t place, points, enough;
    cin >> place >> points >> enough;
    int64_t score = points % 50;

    while (score < enough || !isLucky(score, place)) {
        score += 50;
    }

    cout << max<int64_t>(0, (score - points + 50) / 100) << '\n';
}
