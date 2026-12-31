#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t first, second;
    cin >> first >> second;
    int64_t difference = abs(first - second);
    pair<int64_t, int64_t> best = {lcm(first, second), 0};

    for (int64_t factor = 1; factor * factor <= difference; factor++) {
        if (difference % factor != 0) {
            continue;
        }

        for (int64_t common : {factor, difference / factor}) {
            int64_t shift = (common - first % common) % common;
            best = min(best, {lcm(first + shift, second + shift), shift});
        }
    }

    cout << best.second << '\n';
}
