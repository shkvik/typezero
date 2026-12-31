#include "../../../shared/shared.hpp"

using namespace std;

int main() {
    int64_t left;
    cin >> left;
    vector<int64_t> stolen;

    for (int64_t first = 1; first * first * first <= left; first++) {
        if (left % first != 0) {
            continue;
        }

        int64_t rest = left / first;

        for (int64_t second = first; second * second <= rest; second++) {
            if (rest % second != 0) {
                continue;
            }

            array<int64_t, 3> sides = {first, second, rest / second};

            for (int64_t high : sides) {
                int64_t others = sides[0] + sides[1] + sides[2] - high;
                stolen.push_back((high + 1) * (left / high + 2 * others + 4) - left);
            }
        }
    }

    sort(stolen.begin(), stolen.end());
    cout << stolen.front() << ' ' << stolen.back() << '\n';
}
